clc;
clear;
close all;

%% ================================================================
% BG1 Z=2 FER SIMULATION
%
% Figure 1:
%   FER versus SNR for fixed decoder iterations:
%   [6, 8, 10, 15, 20, 25]
%
% Figure 2:
%   Comparison of:
%       - Fixed 25 iterations
%       - Maximum 64 iterations with early stopping
%   Also shows average iterations used by early stopping.
%
% Decoder:
%   Normalized Min-Sum
%   alpha approximately 0.75
%   normalization = magnitude - floor(magnitude/4)
%   signed six-bit messages: [-32,31]
%% ================================================================

rng(1, 'twister');

%% ================================================================
% USER SETTINGS
%% ================================================================

Z = 2;

snrValues = 0:0.2:9;

fixedIterationList = [6, 8, 10, 15, 20, 25];

maximumEarlyStopIterations = 64;

% Use the exact name of your transmitted-bit file.
transmittedFile = ...
    'transmitted_bits_Z2_10dB_1000frames.txt';

% Number of available encoded frames to use at each SNR.
% The code automatically uses fewer if the file contains fewer frames.
requestedFramesPerSNR = 1000;

% Six-bit signed range.
minimumLLR = -32;
maximumLLR = 31;

% Set false only when debugging the early-stopping logic.
enableEarlyStopping = true;

%% ================================================================
% BG1 DIMENSIONS
%% ================================================================

Kb = 22;
Mb = 46;
Nb = 68;

K = Kb * Z;
M = Mb * Z;
N = Nb * Z;

puncturedLength = 2 * Z;
transmittedLength = N - puncturedLength;

fprintf('\n');
fprintf('====================================================\n');
fprintf('BG1 Z=2 FER performance simulation\n');
fprintf('====================================================\n');
fprintf('Z                          = %d\n', Z);
fprintf('Information length        = %d\n', K);
fprintf('Full codeword length      = %d\n', N);
fprintf('Punctured bits             = %d\n', puncturedLength);
fprintf('Transmitted length        = %d\n', transmittedLength);
fprintf('SNR range                  = %.1f:%.1f:%.1f dB\n', ...
    snrValues(1), snrValues(2)-snrValues(1), snrValues(end));
fprintf('Fixed iterations           = %s\n', ...
    mat2str(fixedIterationList));
fprintf('Early-stop maximum         = %d\n', ...
    maximumEarlyStopIterations);
fprintf('Six-bit LLR range          = [%d,%d]\n', ...
    minimumLLR, maximumLLR);
fprintf('====================================================\n\n');

%% ================================================================
% READ TRANSMITTED-BIT FILE
%% ================================================================

if ~isfile(transmittedFile)
    error(['Could not find:\n%s\n\n' ...
           'Update transmittedFile with the exact filename.'], ...
           transmittedFile);
end

transmittedBitsAll = readmatrix(transmittedFile);

transmittedBitsAll = ...
    remove_empty_rows_and_columns(transmittedBitsAll);

if any(transmittedBitsAll(:) ~= 0 & ...
       transmittedBitsAll(:) ~= 1)

    error('The transmitted-bit file must contain only 0 and 1.');
end

if size(transmittedBitsAll, 2) ~= transmittedLength

    error(['For Z=%d, each row must contain %d transmitted bits.\n' ...
           'The current file contains %d values per row.'], ...
           Z, transmittedLength, ...
           size(transmittedBitsAll, 2));
end

transmittedBitsAll = uint8(transmittedBitsAll);

availableFrames = size(transmittedBitsAll, 1);

framesPerSNR = min(requestedFramesPerSNR, availableFrames);

fprintf('Transmitted-bit file loaded successfully.\n');
fprintf('Available frames           = %d\n', availableFrames);
fprintf('Frames used per SNR        = %d\n\n', framesPerSNR);

%% ================================================================
% BUILD BG1 TANNER GRAPH
%% ================================================================

fprintf('Building BG1 ILS0 Tanner graph...\n');

Hshift = bg1_ils0_shift_table();

[edgeVariable, checkEdges, variableEdges] = ...
    build_bg1_edge_graph(Hshift, Z);

numberOfEdges = numel(edgeVariable);

fprintf('Variable nodes             = %d\n', N);
fprintf('Check nodes                = %d\n', M);
fprintf('Graph edges                = %d\n\n', numberOfEdges);

%% ================================================================
% RESULT ARRAYS
%% ================================================================

numberOfSNRPoints = numel(snrValues);
numberOfFixedCurves = numel(fixedIterationList);

fixedFER = zeros(numberOfSNRPoints, numberOfFixedCurves);
fixedBER = zeros(numberOfSNRPoints, numberOfFixedCurves);

fixedFrameErrors = zeros( ...
    numberOfSNRPoints, numberOfFixedCurves);

earlyStopFER = zeros(numberOfSNRPoints, 1);
earlyStopBER = zeros(numberOfSNRPoints, 1);

earlyStopFrameErrors = zeros(numberOfSNRPoints, 1);

averageEarlyStopIterations = zeros(numberOfSNRPoints, 1);
maximumIterationsObserved = zeros(numberOfSNRPoints, 1);

%% ================================================================
% SNR SWEEP
%% ================================================================

for snrIndex = 1:numberOfSNRPoints

    snrDB = snrValues(snrIndex);

    fprintf('\n');
    fprintf('----------------------------------------------------\n');
    fprintf('Processing SNR = %.2f dB\n', snrDB);
    fprintf('----------------------------------------------------\n');

    %% AWGN parameters

    snrLinear = 10^(snrDB / 10);

    % Unit-energy BPSK convention.
    noiseVariance = 1 / snrLinear;
    noiseSigma = sqrt(noiseVariance);

    %% Error counters

    fixedBitErrorCount = zeros(1, numberOfFixedCurves);
    fixedFrameErrorCount = zeros(1, numberOfFixedCurves);

    earlyBitErrorCount = 0;
    earlyFrameErrorCount = 0;

    totalEarlyIterations = 0;
    maximumEarlyIterationsForSNR = 0;

    %% Process all frames

    for frameIndex = 1:framesPerSNR

        referenceTransmitted = ...
            transmittedBitsAll(frameIndex, :).';

        %% --------------------------------------------------------
        % BPSK
        %
        % bit 0 -> +1
        % bit 1 -> -1
        %% --------------------------------------------------------

        transmittedSymbols = ...
            1 - 2 * double(referenceTransmitted);

        %% AWGN

        receivedSymbols = transmittedSymbols + ...
            noiseSigma * randn(transmittedLength, 1);

        %% Floating-point channel LLR

        channelLLRFloat = ...
            (2 / noiseVariance) * receivedSymbols;

        %% Six-bit quantization

        channelLLRQuantized = round(channelLLRFloat);

        channelLLRQuantized( ...
            channelLLRQuantized > maximumLLR) = ...
            maximumLLR;

        channelLLRQuantized( ...
            channelLLRQuantized < minimumLLR) = ...
            minimumLLR;

        channelLLRQuantized = int16(channelLLRQuantized);

        %% Restore the punctured positions

        fullChannelLLR = zeros(N, 1, 'int16');

        fullChannelLLR(puncturedLength + 1:end) = ...
            channelLLRQuantized;

        %% --------------------------------------------------------
        % FIXED-ITERATION DECODING
        %
        % One decoder execution returns hard decisions at:
        % 6, 8, 10, 15, 20 and 25 iterations.
        %% --------------------------------------------------------

        fixedDecodedFull = ...
            normalized_min_sum_checkpoints( ...
                fullChannelLLR, ...
                edgeVariable, ...
                checkEdges, ...
                variableEdges, ...
                fixedIterationList, ...
                minimumLLR, ...
                maximumLLR);

        for iterationIndex = 1:numberOfFixedCurves

            decodedTransmitted = ...
                fixedDecodedFull( ...
                    puncturedLength + 1:end, ...
                    iterationIndex);

            errorVector = ...
                decodedTransmitted ~= referenceTransmitted;

            numberOfBitErrors = sum(errorVector);

            fixedBitErrorCount(iterationIndex) = ...
                fixedBitErrorCount(iterationIndex) + ...
                numberOfBitErrors;

            if numberOfBitErrors > 0
                fixedFrameErrorCount(iterationIndex) = ...
                    fixedFrameErrorCount(iterationIndex) + 1;
            end
        end

        %% --------------------------------------------------------
        % MAXIMUM 64 ITERATIONS WITH EARLY STOPPING
        %% --------------------------------------------------------

        [earlyDecodedFull, iterationsUsed] = ...
            normalized_min_sum_early_stopping( ...
                fullChannelLLR, ...
                edgeVariable, ...
                checkEdges, ...
                variableEdges, ...
                maximumEarlyStopIterations, ...
                enableEarlyStopping, ...
                minimumLLR, ...
                maximumLLR);

        earlyDecodedTransmitted = ...
            earlyDecodedFull(puncturedLength + 1:end);

        earlyErrorVector = ...
            earlyDecodedTransmitted ~= referenceTransmitted;

        earlyBitErrors = sum(earlyErrorVector);

        earlyBitErrorCount = ...
            earlyBitErrorCount + earlyBitErrors;

        if earlyBitErrors > 0
            earlyFrameErrorCount = ...
                earlyFrameErrorCount + 1;
        end

        totalEarlyIterations = ...
            totalEarlyIterations + iterationsUsed;

        maximumEarlyIterationsForSNR = max( ...
            maximumEarlyIterationsForSNR, ...
            iterationsUsed);

        %% Progress display

        if mod(frameIndex, 100) == 0 || ...
                frameIndex == framesPerSNR

            fprintf('Processed %4d / %4d frames\n', ...
                frameIndex, framesPerSNR);
        end
    end

    %% ============================================================
    % CALCULATE ERROR RATES FOR THIS SNR
    %% ============================================================

    totalComparedBits = ...
        framesPerSNR * transmittedLength;

    fixedBER(snrIndex, :) = ...
        fixedBitErrorCount / totalComparedBits;

    fixedFER(snrIndex, :) = ...
        fixedFrameErrorCount / framesPerSNR;

    fixedFrameErrors(snrIndex, :) = ...
        fixedFrameErrorCount;

    earlyStopBER(snrIndex) = ...
        earlyBitErrorCount / totalComparedBits;

    earlyStopFER(snrIndex) = ...
        earlyFrameErrorCount / framesPerSNR;

    earlyStopFrameErrors(snrIndex) = ...
        earlyFrameErrorCount;

    averageEarlyStopIterations(snrIndex) = ...
        totalEarlyIterations / framesPerSNR;

    maximumIterationsObserved(snrIndex) = ...
        maximumEarlyIterationsForSNR;

    %% Display fixed-iteration results

    for iterationIndex = 1:numberOfFixedCurves

        fprintf(['SNR = %4.1f dB | Iter = %2d | ' ...
                 'BER = %.6e | FER = %.6f | ' ...
                 'FE = %d/%d\n'], ...
                 snrDB, ...
                 fixedIterationList(iterationIndex), ...
                 fixedBER(snrIndex, iterationIndex), ...
                 fixedFER(snrIndex, iterationIndex), ...
                 fixedFrameErrors(snrIndex, iterationIndex), ...
                 framesPerSNR);
    end

    %% Display early-stopping result

    fprintf(['SNR = %4.1f dB | Max 64 + ES | ' ...
             'BER = %.6e | FER = %.6f | ' ...
             'FE = %d/%d | Avg iter = %.2f\n'], ...
             snrDB, ...
             earlyStopBER(snrIndex), ...
             earlyStopFER(snrIndex), ...
             earlyStopFrameErrors(snrIndex), ...
             framesPerSNR, ...
             averageEarlyStopIterations(snrIndex));
end

%% ================================================================
% SAVE NUMERICAL RESULTS
%% ================================================================

fixedResultsTable = table(snrValues.', ...
    'VariableNames', {'SNR_dB'});

for iterationIndex = 1:numberOfFixedCurves

    iterationValue = fixedIterationList(iterationIndex);

    fixedResultsTable.(sprintf('FER_Iter%d', iterationValue)) = ...
        fixedFER(:, iterationIndex);

    fixedResultsTable.(sprintf('BER_Iter%d', iterationValue)) = ...
        fixedBER(:, iterationIndex);

    fixedResultsTable.(sprintf('FrameErrors_Iter%d', iterationValue)) = ...
        fixedFrameErrors(:, iterationIndex);
end

writetable( ...
    fixedResultsTable, ...
    'Z2_fixed_iteration_FER_results.csv');

earlyStoppingResultsTable = table( ...
    snrValues.', ...
    fixedFER(:, fixedIterationList == 25), ...
    fixedBER(:, fixedIterationList == 25), ...
    earlyStopFER, ...
    earlyStopBER, ...
    earlyStopFrameErrors, ...
    averageEarlyStopIterations, ...
    maximumIterationsObserved, ...
    'VariableNames', { ...
        'SNR_dB', ...
        'FER_Fixed25', ...
        'BER_Fixed25', ...
        'FER_Max64EarlyStopping', ...
        'BER_Max64EarlyStopping', ...
        'FrameErrors_Max64EarlyStopping', ...
        'AverageIterations', ...
        'MaximumIterationsObserved'});

writetable( ...
    earlyStoppingResultsTable, ...
    'Z2_early_stopping_64_results.csv');

save( ...
    'Z2_FER_simulation_workspace.mat', ...
    'Z', ...
    'snrValues', ...
    'fixedIterationList', ...
    'framesPerSNR', ...
    'fixedFER', ...
    'fixedBER', ...
    'earlyStopFER', ...
    'earlyStopBER', ...
    'averageEarlyStopIterations', ...
    'maximumIterationsObserved');

%% ================================================================
% FIGURE 1
% FER VS SNR FOR FIXED ITERATION COUNTS
%% ================================================================

% FER values of zero cannot be displayed on a logarithmic axis.
% This floor is used only for plotting.
plotFloor = 0.5 / framesPerSNR;

fixedFERForPlot = max(fixedFER, plotFloor);

figure('Name', ...
    'Z2 FER for Fixed Iteration Counts');

hold on;

markers = {'o', 's', '^', 'd', 'v', 'x'};

for iterationIndex = 1:numberOfFixedCurves

    semilogy( ...
        snrValues, ...
        fixedFERForPlot(:, iterationIndex), ...
        ['-' markers{iterationIndex}], ...
        'LineWidth', 1.5, ...
        'MarkerSize', 5, ...
        'DisplayName', sprintf( ...
            '%d iterations', ...
            fixedIterationList(iterationIndex)));
end

grid on;
box on;

xlabel('SNR (dB)');
ylabel('Frame Error Rate (FER)');

title('BG1, Z = 2: FER versus SNR for Fixed Decoder Iterations');

legend('Location', 'southwest');

xlim([snrValues(1), snrValues(end)]);
ylim([plotFloor, 1]);

exportgraphics( ...
    gcf, ...
    'Figure1_Z2_FER_fixed_iterations.png', ...
    'Resolution', 300);

savefig( ...
    gcf, ...
    'Figure1_Z2_FER_fixed_iterations.fig');

%% ================================================================
% FIGURE 2
% FIXED 25 VS MAXIMUM 64 WITH EARLY STOPPING
%% ================================================================

fixed25Index = find(fixedIterationList == 25, 1);

fixed25FERForPlot = max( ...
    fixedFER(:, fixed25Index), ...
    plotFloor);

earlyFERForPlot = max( ...
    earlyStopFER, ...
    plotFloor);

figure('Name', ...
    'Z2 Maximum 64 Iterations with Early Stopping');

tiledlayout(2, 1, ...
    'TileSpacing', 'compact', ...
    'Padding', 'compact');

%% Top panel: FER comparison

nexttile;

semilogy( ...
    snrValues, ...
    fixed25FERForPlot, ...
    '-o', ...
    'LineWidth', 1.5, ...
    'MarkerSize', 5, ...
    'DisplayName', 'Fixed 25 iterations');

hold on;

semilogy( ...
    snrValues, ...
    earlyFERForPlot, ...
    '-s', ...
    'LineWidth', 1.5, ...
    'MarkerSize', 5, ...
    'DisplayName', 'Maximum 64 with early stopping');

grid on;
box on;

xlabel('SNR (dB)');
ylabel('FER');

title('BG1, Z = 2: FER with Maximum 64-Iteration Early Stopping');

legend('Location', 'southwest');

xlim([snrValues(1), snrValues(end)]);
ylim([plotFloor, 1]);

%% Bottom panel: average iterations

nexttile;

plot( ...
    snrValues, ...
    averageEarlyStopIterations, ...
    '-o', ...
    'LineWidth', 1.5, ...
    'MarkerSize', 5);

hold on;

yline( ...
    maximumEarlyStopIterations, ...
    '--', ...
    'Maximum = 64');

grid on;
box on;

xlabel('SNR (dB)');
ylabel('Average iterations');

title('Average Decoder Iterations with Early Stopping');

xlim([snrValues(1), snrValues(end)]);
ylim([0, maximumEarlyStopIterations + 2]);

exportgraphics( ...
    gcf, ...
    'Figure2_Z2_max64_early_stopping.png', ...
    'Resolution', 300);

savefig( ...
    gcf, ...
    'Figure2_Z2_max64_early_stopping.fig');

%% ================================================================
% FINAL REPORT
%% ================================================================

fprintf('\n');
fprintf('====================================================\n');
fprintf('SIMULATION COMPLETED\n');
fprintf('====================================================\n');
fprintf('Figure 1:\n');
fprintf('  Figure1_Z2_FER_fixed_iterations.png\n');
fprintf('  Figure1_Z2_FER_fixed_iterations.fig\n\n');

fprintf('Figure 2:\n');
fprintf('  Figure2_Z2_max64_early_stopping.png\n');
fprintf('  Figure2_Z2_max64_early_stopping.fig\n\n');

fprintf('CSV files:\n');
fprintf('  Z2_fixed_iteration_FER_results.csv\n');
fprintf('  Z2_early_stopping_64_results.csv\n\n');

fprintf('MATLAB workspace:\n');
fprintf('  Z2_FER_simulation_workspace.mat\n');
fprintf('====================================================\n');


%% ================================================================
% FUNCTION:
% NORMALIZED MIN-SUM AT FIXED ITERATION CHECKPOINTS
%% ================================================================

function decodedAtCheckpoints = ...
    normalized_min_sum_checkpoints( ...
        channelLLR, ...
        edgeVariable, ...
        checkEdges, ...
        variableEdges, ...
        checkpointIterations, ...
        minimumLLR, ...
        maximumLLR)

    numberOfVariables = numel(variableEdges);
    numberOfChecks = numel(checkEdges);
    numberOfEdges = numel(edgeVariable);

    maximumIteration = max(checkpointIterations);

    numberOfCheckpoints = numel(checkpointIterations);

    decodedAtCheckpoints = zeros( ...
        numberOfVariables, ...
        numberOfCheckpoints, ...
        'uint8');

    checkMessage = zeros( ...
        numberOfEdges, 1, 'int16');

    checkpointCounter = 1;

    for iteration = 1:maximumIteration

        %% Variable-to-check update

        variableTotal = int32(channelLLR);

        for variableIndex = 1:numberOfVariables

            connectedEdges = variableEdges{variableIndex};

            if ~isempty(connectedEdges)

                variableTotal(variableIndex) = ...
                    variableTotal(variableIndex) + ...
                    sum(int32(checkMessage(connectedEdges)));
            end
        end

        variableMessage = zeros( ...
            numberOfEdges, 1, 'int16');

        for edgeIndex = 1:numberOfEdges

            variableIndex = edgeVariable(edgeIndex);

            extrinsicValue = ...
                variableTotal(variableIndex) - ...
                int32(checkMessage(edgeIndex));

            variableMessage(edgeIndex) = ...
                saturate_signed( ...
                    extrinsicValue, ...
                    minimumLLR, ...
                    maximumLLR);
        end

        %% Check-node update

        checkMessage = check_node_update( ...
            variableMessage, ...
            checkEdges, ...
            numberOfChecks, ...
            numberOfEdges, ...
            minimumLLR, ...
            maximumLLR);

        %% Hard decision at required checkpoints

        if checkpointCounter <= numberOfCheckpoints && ...
                iteration == ...
                checkpointIterations(checkpointCounter)

            posteriorLLR = calculate_posterior_llr( ...
                channelLLR, ...
                checkMessage, ...
                variableEdges, ...
                minimumLLR, ...
                maximumLLR);

            decodedAtCheckpoints(:, checkpointCounter) = ...
                uint8(posteriorLLR < 0);

            checkpointCounter = checkpointCounter + 1;
        end
    end
end


%% ================================================================
% FUNCTION:
% NORMALIZED MIN-SUM WITH EARLY STOPPING
%% ================================================================

function [decodedBits, iterationsUsed] = ...
    normalized_min_sum_early_stopping( ...
        channelLLR, ...
        edgeVariable, ...
        checkEdges, ...
        variableEdges, ...
        maximumIterations, ...
        enableEarlyStopping, ...
        minimumLLR, ...
        maximumLLR)

    numberOfVariables = numel(variableEdges);
    numberOfChecks = numel(checkEdges);
    numberOfEdges = numel(edgeVariable);

    checkMessage = zeros( ...
        numberOfEdges, 1, 'int16');

    decodedBits = uint8(channelLLR < 0);
    iterationsUsed = maximumIterations;

    for iteration = 1:maximumIterations

        %% Variable-to-check update

        variableTotal = int32(channelLLR);

        for variableIndex = 1:numberOfVariables

            connectedEdges = variableEdges{variableIndex};

            if ~isempty(connectedEdges)

                variableTotal(variableIndex) = ...
                    variableTotal(variableIndex) + ...
                    sum(int32(checkMessage(connectedEdges)));
            end
        end

        variableMessage = zeros( ...
            numberOfEdges, 1, 'int16');

        for edgeIndex = 1:numberOfEdges

            variableIndex = edgeVariable(edgeIndex);

            extrinsicValue = ...
                variableTotal(variableIndex) - ...
                int32(checkMessage(edgeIndex));

            variableMessage(edgeIndex) = ...
                saturate_signed( ...
                    extrinsicValue, ...
                    minimumLLR, ...
                    maximumLLR);
        end

        %% Check-node update

        checkMessage = check_node_update( ...
            variableMessage, ...
            checkEdges, ...
            numberOfChecks, ...
            numberOfEdges, ...
            minimumLLR, ...
            maximumLLR);

        %% Posterior LLR and hard decision

        posteriorLLR = calculate_posterior_llr( ...
            channelLLR, ...
            checkMessage, ...
            variableEdges, ...
            minimumLLR, ...
            maximumLLR);

        decodedBits = uint8(posteriorLLR < 0);

        %% Syndrome-based early stopping

        if enableEarlyStopping

            syndromePassed = check_syndrome( ...
                decodedBits, ...
                edgeVariable, ...
                checkEdges);

            if syndromePassed
                iterationsUsed = iteration;
                return;
            end
        end
    end
end


%% ================================================================
% FUNCTION:
% CHECK-NODE UPDATE
%% ================================================================

function newCheckMessage = check_node_update( ...
    variableMessage, ...
    checkEdges, ...
    numberOfChecks, ...
    numberOfEdges, ...
    minimumLLR, ...
    maximumLLR)

    newCheckMessage = zeros( ...
        numberOfEdges, 1, 'int16');

    for checkIndex = 1:numberOfChecks

        edges = checkEdges{checkIndex};

        if isempty(edges)
            continue;
        end

        incomingMessages = ...
            int16(variableMessage(edges));

        signs = incomingMessages < 0;

        magnitudes = abs(int32(incomingMessages));

        totalSign = mod(sum(signs), 2);

        [minimumOne, minimumPosition] = ...
            min(magnitudes);

        if numel(magnitudes) > 1

            temporaryMagnitudes = magnitudes;

            temporaryMagnitudes(minimumPosition) = ...
                intmax('int32');

            minimumTwo = min(temporaryMagnitudes);
        else
            minimumTwo = minimumOne;
        end

        for localEdgeIndex = 1:numel(edges)

            if localEdgeIndex == minimumPosition
                outputMagnitude = minimumTwo;
            else
                outputMagnitude = minimumOne;
            end

            % RTL-style normalization:
            %
            % alpha approximately 0.75
            %
            % output = x - floor(x/4)

            outputMagnitude = ...
                outputMagnitude - ...
                bitshift(outputMagnitude, -2);

            outputSign = xor( ...
                logical(totalSign), ...
                signs(localEdgeIndex));

            if outputSign
                outputValue = -outputMagnitude;
            else
                outputValue = outputMagnitude;
            end

            newCheckMessage(edges(localEdgeIndex)) = ...
                saturate_signed( ...
                    outputValue, ...
                    minimumLLR, ...
                    maximumLLR);
        end
    end
end


%% ================================================================
% FUNCTION:
% CALCULATE POSTERIOR LLR
%% ================================================================

function posteriorLLR = calculate_posterior_llr( ...
    channelLLR, ...
    checkMessage, ...
    variableEdges, ...
    minimumLLR, ...
    maximumLLR)

    numberOfVariables = numel(variableEdges);

    posteriorLLR = int32(channelLLR);

    for variableIndex = 1:numberOfVariables

        connectedEdges = variableEdges{variableIndex};

        if ~isempty(connectedEdges)

            posteriorLLR(variableIndex) = ...
                posteriorLLR(variableIndex) + ...
                sum(int32(checkMessage(connectedEdges)));
        end
    end

    posteriorLLR = saturate_signed( ...
        posteriorLLR, ...
        minimumLLR, ...
        maximumLLR);
end


%% ================================================================
% FUNCTION:
% SYNDROME CHECK
%% ================================================================

function passed = check_syndrome( ...
    decodedBits, ...
    edgeVariable, ...
    checkEdges)

    passed = true;

    for checkIndex = 1:numel(checkEdges)

        edges = checkEdges{checkIndex};

        connectedVariables = edgeVariable(edges);

        parityValue = mod( ...
            sum(double(decodedBits(connectedVariables))), ...
            2);

        if parityValue ~= 0
            passed = false;
            return;
        end
    end
end


%% ================================================================
% FUNCTION:
% BUILD BG1 EDGE GRAPH
%% ================================================================

function [edgeVariable, checkEdges, variableEdges] = ...
    build_bg1_edge_graph(Hshift, Z)

    [numberOfBlockRows, numberOfBlockColumns] = ...
        size(Hshift);

    numberOfChecks = numberOfBlockRows * Z;
    numberOfVariables = numberOfBlockColumns * Z;

    nonzeroBlocks = sum(Hshift(:) >= 0);

    maximumEdges = nonzeroBlocks * Z;

    edgeVariable = zeros(maximumEdges, 1);
    edgeCheck = zeros(maximumEdges, 1);

    edgeCounter = 0;

    for blockRow = 1:numberOfBlockRows

        for blockColumn = 1:numberOfBlockColumns

            shiftValue = ...
                Hshift(blockRow, blockColumn);

            if shiftValue < 0
                continue;
            end

            reducedShift = mod(shiftValue, Z);

            for localRow = 0:Z-1

                localColumn = mod( ...
                    localRow + reducedShift, Z);

                checkIndex = ...
                    (blockRow - 1) * Z + ...
                    localRow + 1;

                variableIndex = ...
                    (blockColumn - 1) * Z + ...
                    localColumn + 1;

                edgeCounter = edgeCounter + 1;

                edgeCheck(edgeCounter) = checkIndex;
                edgeVariable(edgeCounter) = variableIndex;
            end
        end
    end

    edgeCheck = edgeCheck(1:edgeCounter);
    edgeVariable = edgeVariable(1:edgeCounter);

    checkEdges = accumarray( ...
        edgeCheck, ...
        (1:edgeCounter).', ...
        [numberOfChecks, 1], ...
        @(values) {values}, ...
        {[]});

    variableEdges = accumarray( ...
        edgeVariable, ...
        (1:edgeCounter).', ...
        [numberOfVariables, 1], ...
        @(values) {values}, ...
        {[]});
end


%% ================================================================
% FUNCTION:
% SIGNED SIX-BIT SATURATION
%% ================================================================

function outputValue = saturate_signed( ...
    inputValue, ...
    minimumValue, ...
    maximumValue)

    inputValue = int32(inputValue);

    inputValue(inputValue > maximumValue) = ...
        maximumValue;

    inputValue(inputValue < minimumValue) = ...
        minimumValue;

    outputValue = int16(inputValue);
end


%% ================================================================
% FUNCTION:
% REMOVE EMPTY ROWS AND COLUMNS
%% ================================================================

function output = remove_empty_rows_and_columns(input)

    output = input;

    output(all(isnan(output), 2), :) = [];

    output(:, all(isnan(output), 1)) = [];

    if any(isnan(output(:)))
        error(['The transmitted-bit file contains missing ' ...
               'values inside a frame.']);
    end
end

function Hshift = bg1_ils0_shift_table()

    Mb = 46;
    Nb = 68;

    Hshift = -ones(Mb, Nb);

    rows = cell(Mb, 1);

    rows{1} = [
         0 250;  1 69;   2 226;  3 159;
         5 100;  6 10;   9 59;  10 229;
        11 110; 12 191; 13 9;   15 195;
        16 23;  18 190; 19 35;  20 239;
        21 31;  22 1;   23 0
    ];

    rows{2} = [
         0 2;    2 239;  3 117;  4 124;
         5 71;   7 222;  8 104;  9 173;
        11 220; 12 102; 14 109; 15 132;
        16 142; 17 155; 19 255; 21 28;
        22 0;   23 0;   24 0
    ];

    rows{3} = [
         0 106;  1 111;  2 185;  4 63;
         5 117;  6 93;   7 229;  8 177;
         9 95;  10 39;  13 142; 14 225;
        15 225; 17 245; 18 205; 19 251;
        20 117; 24 0;   25 0
    ];

    rows{4} = [
         0 121;  1 89;   3 84;   4 20;
         6 150;  7 131;  8 243; 10 136;
        11 86;  12 246; 13 219; 14 211;
        16 240; 17 76;  18 244; 20 144;
        21 12;  22 1;   25 0
    ];

    rows{5} = [
        0 157;
        1 102;
        26 0
    ];

    rows{6} = [
         0 205;  1 236;  3 194; 12 231;
        16 28;  21 123; 22 115; 27 0
    ];

    rows{7} = [
         0 183;  6 22;  10 28; 11 87;
        13 244; 17 253; 18 157; 20 211;
        28 0
    ];

    rows{8} = [
         0 220;  1 44;  4 159; 7 31;
         8 167; 14 104; 29 0
    ];

    rows{9} = [
         0 112;  1 4;    3 7;   12 211;
        16 102; 19 164; 21 109; 22 241;
        24 90;  30 0
    ];

    rows{10} = [
         0 103;  1 182; 10 100; 11 21;
        13 142; 17 14;  18 61;  20 216;
        31 0
    ];

    rows{11} = [
         1 98;  2 149; 4 167; 7 160;
         8 49; 14 58; 32 0
    ];

    rows{12} = [
         0 77;  1 41;  12 83; 16 182;
        21 78; 22 252; 23 22; 33 0
    ];

    rows{13} = [
         0 160;  1 42; 10 21; 11 32;
        13 234; 18 7;  34 0
    ];

    rows{14} = [
         0 177; 3 248; 7 151; 20 185;
        23 62; 35 0
    ];

    rows{15} = [
         0 206; 12 55; 15 206; 16 127;
        17 16;  21 229; 36 0
    ];

    rows{16} = [
         0 40;  1 96; 10 65; 13 63;
        18 75; 25 179; 37 0
    ];

    rows{17} = [
         1 64; 3 49; 11 49; 20 51;
        22 154; 38 0
    ];

    rows{18} = [
         0 7; 14 164; 16 59; 17 1;
        21 144; 39 0
    ];

    rows{19} = [
         1 42; 12 233; 13 8; 18 155;
        19 147; 40 0
    ];

    rows{20} = [
         0 60; 1 73; 7 72; 8 127;
        10 224; 41 0
    ];

    rows{21} = [
         0 151; 3 186; 9 217; 11 47;
        22 160; 42 0
    ];

    rows{22} = [
         1 249; 5 121; 16 100; 20 131;
        21 171; 43 0
    ];

    rows{23} = [
         0 84; 12 142; 13 188; 17 158;
        44 0
    ];

    rows{24} = [
         1 156; 2 147; 10 170; 18 152;
        45 0
    ];

    rows{25} = [
         0 112; 3 86; 4 236; 11 116;
        22 222; 46 0
    ];

    rows{26} = [
         1 23; 6 136; 7 116; 14 182;
        47 0
    ];

    rows{27} = [
         0 195; 2 243; 4 215; 15 61;
        48 0
    ];

    rows{28} = [
         1 25; 6 104; 8 194; 49 0
    ];

    rows{29} = [
         0 128; 4 165; 19 181; 21 63;
        50 0
    ];

    rows{30} = [
         1 86; 14 236; 18 84; 25 6;
        51 0
    ];

    rows{31} = [
         0 216; 10 73; 13 120; 24 9;
        52 0
    ];

    rows{32} = [
         1 95; 7 177; 22 172; 25 61;
        53 0
    ];

    rows{33} = [
         0 221; 12 112; 14 199; 24 121;
        54 0
    ];

    rows{34} = [
         1 2; 2 187; 11 41; 21 211;
        55 0
    ];

    rows{35} = [
         0 127; 7 167; 15 164; 17 159;
        56 0
    ];

    rows{36} = [
         1 161; 6 197; 12 207; 22 103;
        57 0
    ];

    rows{37} = [
         0 37; 14 105; 15 51; 18 120;
        58 0
    ];

    rows{38} = [
         1 198; 13 220; 23 122; 59 0
    ];

    rows{39} = [
         0 167; 9 151; 10 157; 12 163;
        60 0
    ];

    rows{40} = [
         1 173; 3 139; 7 149; 19 0;
        61 0
    ];

    rows{41} = [
         0 157; 8 137; 17 149; 62 0
    ];

    rows{42} = [
         1 167; 3 173; 9 139; 18 151;
        63 0
    ];

    rows{43} = [
         0 149; 4 157; 24 137; 64 0
    ];

    rows{44} = [
         1 151; 16 163; 18 173; 25 139;
        65 0
    ];

    rows{45} = [
         0 139; 7 157; 8 163; 22 173;
        66 0
    ];

    rows{46} = [
         1 149; 6 151; 10 167; 67 0
    ];

    for row = 1:Mb

        entries = rows{row};

        for entry = 1:size(entries, 1)

            rtlColumn = entries(entry, 1);
            shiftValue = entries(entry, 2);

            Hshift(row, rtlColumn + 1) = shiftValue;
        end
    end
end