clc;
clear;
close all;

%% ================================================================
% FIND SNR AT FER = 0.1
%
% Configurations:
%   BG1, ILS0
%   Z = 2 and Z = 384
%   Normalized Min-Sum decoder
%   Normalization = 0.75
%   Maximum iterations = 25
%   Signed 6-bit LLR = [-32,31]
%
% Required files:
%   transmitted_bits_Z2.txt
%   transmitted_bits_Z384.txt
%   bg1_ils0_shift_table.m
%
% Each row of the transmitted-bit file must contain one punctured
% codeword:
%
%   Z = 2   -> 132 bits per row
%   Z = 384 -> 25344 bits per row
%% ================================================================

rng(1, 'twister');

%% Decoder configuration

maximumIterations = 25;

minimumLLR = -32;
maximumLLR = 31;

targetFER = 0.1;

%% Test configurations

% configurations(1).Z = 2;
% configurations(1).transmittedFile = ...
%     'transmitted_bits_Z2.txt';
% 
% % Broad first-stage search
% configurations(1).coarseSNR = 0:0.25:4;
% 
% % Number of frames used at each coarse SNR
% configurations(1).coarseFrames = 500;

configurations(1).Z = 384;
configurations(1).transmittedFile = ...
    'transmitted_bits_Z384.txt';

% Broad first-stage search
configurations(1).coarseSNR = -0.019:0.001:-0.015;

% Z = 384 decoding is much more computationally expensive.
configurations(1).coarseFrames = 500;


%% Store final results

finalResults = table();

%% ================================================================
% Process both lifting sizes
%% ================================================================

for configurationIndex = 1:numel(configurations)

    Z = configurations(configurationIndex).Z;

    transmittedFile = ...
        configurations(configurationIndex).transmittedFile;

    coarseSNR = ...
        configurations(configurationIndex).coarseSNR;

    coarseFramesRequested = ...
        configurations(configurationIndex).coarseFrames;

    fprintf('\n');
    fprintf('====================================================\n');
    fprintf('Processing Z = %d\n', Z);
    fprintf('====================================================\n');

    %% BG1 dimensions

    Kb = 22;
    Mb = 46;
    Nb = 68;

    K = Kb * Z;
    M = Mb * Z;
    N = Nb * Z;

    puncturedLength = 2 * Z;
    transmittedLength = N - puncturedLength;

    fprintf('Information length   = %d\n', K);
    fprintf('Full codeword length = %d\n', N);
    fprintf('Punctured bits       = %d\n', puncturedLength);
    fprintf('Transmitted length   = %d\n', transmittedLength);

    %% Read transmitted-bit file

    if ~isfile(transmittedFile)
        error('Could not find transmitted file: %s', ...
            transmittedFile);
    end

    transmittedBitsAll = readmatrix(transmittedFile);

    transmittedBitsAll = ...
        remove_empty_rows_and_columns(transmittedBitsAll);

    if any(transmittedBitsAll(:) ~= 0 & ...
           transmittedBitsAll(:) ~= 1)

        error(['The transmitted file for Z = %d must contain ' ...
               'only zeros and ones.'], Z);
    end

    if size(transmittedBitsAll, 2) ~= transmittedLength

        error(['For Z = %d, each transmitted frame must contain ' ...
               '%d bits, but the file contains %d.'], ...
               Z, transmittedLength, ...
               size(transmittedBitsAll, 2));
    end

    transmittedBitsAll = uint8(transmittedBitsAll);

    availableFrames = size(transmittedBitsAll, 1);

    coarseFrames = min( ...
        coarseFramesRequested, availableFrames);

    fprintf('Available frames      = %d\n', availableFrames);
    fprintf('Coarse frames/SNR     = %d\n', coarseFrames);

    %% Build Tanner graph once

    fprintf('Building BG1 Tanner graph...\n');

    Hshift = bg1_ils0_shift_table();

    [edgeVariable, checkEdges, variableEdges] = ...
        build_bg1_edge_graph(Hshift, Z);

    fprintf('Variable nodes        = %d\n', N);
    fprintf('Check nodes           = %d\n', M);
    fprintf('Graph edges           = %d\n', ...
        numel(edgeVariable));

    %% ============================================================
    % Stage 1: Coarse SNR sweep
    %% ============================================================

    fprintf('\nStarting coarse SNR sweep...\n');

    [coarseBER, coarseFER, coarseFrameErrors] = ...
        run_snr_sweep( ...
            transmittedBitsAll, ...
            coarseFrames, ...
            coarseSNR, ...
            Z, ...
            edgeVariable, ...
            checkEdges, ...
            variableEdges, ...
            maximumIterations, ...
            minimumLLR, ...
            maximumLLR);

    %% Find closest coarse point

    [~, coarseClosestIndex] = ...
        min(abs(coarseFER - targetFER));

    coarseClosestSNR = ...
        coarseSNR(coarseClosestIndex);

    fprintf('\nClosest coarse point:\n');
    fprintf('SNR = %.3f dB\n', coarseClosestSNR);
    fprintf('FER = %.6f\n', ...
        coarseFER(coarseClosestIndex));

    %% ============================================================
    % Stage 2: Fine sweep around closest coarse point
    %% ============================================================

    fineStart = coarseClosestSNR - 0.30;
    fineStop = coarseClosestSNR + 0.30;

    fineSNR = fineStart:0.05:fineStop;

    if Z == 2
        fineFrames = min(1000, availableFrames);
    else
        fineFrames = min(300, availableFrames);
    end

    fprintf('\nStarting fine SNR sweep...\n');
    fprintf('Fine range = %.2f to %.2f dB\n', ...
        fineSNR(1), fineSNR(end));
    fprintf('Fine frames/SNR = %d\n', fineFrames);

    [fineBER, fineFER, fineFrameErrors] = ...
        run_snr_sweep( ...
            transmittedBitsAll, ...
            fineFrames, ...
            fineSNR, ...
            Z, ...
            edgeVariable, ...
            checkEdges, ...
            variableEdges, ...
            maximumIterations, ...
            minimumLLR, ...
            maximumLLR);

    %% Find measured SNR closest to FER = 0.1

    [~, closestIndex] = ...
        min(abs(fineFER - targetFER));

    measuredSNR = fineSNR(closestIndex);
    measuredFER = fineFER(closestIndex);
    measuredBER = fineBER(closestIndex);

    %% Estimate crossing by interpolation

    interpolatedSNR = estimate_snr_at_target_fer( ...
        fineSNR, fineFER, targetFER);

    fprintf('\n');
    fprintf('====================================================\n');
    fprintf('RESULT FOR Z = %d\n', Z);
    fprintf('====================================================\n');
    fprintf('Closest measured SNR = %.3f dB\n', measuredSNR);
    fprintf('Measured FER          = %.6f\n', measuredFER);
    fprintf('Measured BER          = %.6e\n', measuredBER);

    if isnan(interpolatedSNR)
        fprintf(['Interpolated SNR could not be determined because ' ...
                 'the fine sweep did not cross FER = %.2f.\n'], ...
                 targetFER);
    else
        fprintf('Interpolated SNR      = %.3f dB\n', ...
            interpolatedSNR);
    end

    fprintf('====================================================\n');

    %% Store result

    newResult = table( ...
        Z, ...
        measuredSNR, ...
        measuredFER, ...
        measuredBER, ...
        interpolatedSNR, ...
        fineFrames, ...
        'VariableNames', { ...
            'Z', ...
            'ClosestMeasuredSNR_dB', ...
            'MeasuredFER', ...
            'MeasuredBER', ...
            'InterpolatedSNR_dB', ...
            'FramesPerSNR'});

    finalResults = [finalResults; newResult];

    %% Save numerical results

    coarseTable = table( ...
        coarseSNR.', ...
        coarseBER, ...
        coarseFER, ...
        coarseFrameErrors, ...
        'VariableNames', { ...
            'SNR_dB', ...
            'BER', ...
            'FER', ...
            'FrameErrors'});

    fineTable = table( ...
        fineSNR.', ...
        fineBER, ...
        fineFER, ...
        fineFrameErrors, ...
        'VariableNames', { ...
            'SNR_dB', ...
            'BER', ...
            'FER', ...
            'FrameErrors'});

    writetable( ...
        coarseTable, ...
        sprintf('coarse_snr_results_Z%d.csv', Z));

    writetable( ...
        fineTable, ...
        sprintf('fine_snr_results_Z%d.csv', Z));

    %% ============================================================
    % FER graph
    %% ============================================================

    figure;

    semilogy( ...
        fineSNR, ...
        max(fineFER, 1 / fineFrames), ...
        '-o', ...
        'LineWidth', 1.5);

    hold on;

    yline(targetFER, '--', ...
        sprintf('FER = %.1f', targetFER));

    if ~isnan(interpolatedSNR)
        xline(interpolatedSNR, '--', ...
            sprintf('SNR = %.3f dB', interpolatedSNR));
    end

    grid on;

    xlabel('SNR (dB)');
    ylabel('Frame error rate');

    title(sprintf( ...
        'FER versus SNR for BG1, Z = %d', Z));

    %% ============================================================
    % BER graph
    %% ============================================================

    figure;

    semilogy( ...
        fineSNR, ...
        max(fineBER, 1 / (fineFrames * transmittedLength)), ...
        '-o', ...
        'LineWidth', 1.5);

    grid on;

    xlabel('SNR (dB)');
    ylabel('Bit error rate');

    title(sprintf( ...
        'BER versus SNR for BG1, Z = %d', Z));

    %% FER and BER together

    figure;

    semilogy( ...
        fineSNR, ...
        max(fineFER, 1 / fineFrames), ...
        '-o', ...
        'LineWidth', 1.5);

    hold on;

    semilogy( ...
        fineSNR, ...
        max(fineBER, 1 / (fineFrames * transmittedLength)), ...
        '-s', ...
        'LineWidth', 1.5);

    yline(targetFER, '--');

    grid on;

    xlabel('SNR (dB)');
    ylabel('Error rate');

    title(sprintf( ...
        'BER and FER versus SNR for BG1, Z = %d', Z));

    legend('FER', 'BER', 'FER = 0.1', ...
        'Location', 'best');
end

%% Save final summary

writetable(finalResults, ...
    'snr_at_fer_01_summary.csv');

fprintf('\n');
fprintf('====================================================\n');
fprintf('FINAL SUMMARY\n');
fprintf('====================================================\n');

disp(finalResults);

fprintf('Summary saved to:\n');
fprintf('snr_at_fer_01_summary.csv\n');


%% ================================================================
% RUN SNR SWEEP
%% ================================================================

function [BER, FER, frameErrorsAtSNR] = ...
    run_snr_sweep( ...
        transmittedBitsAll, ...
        numberOfFrames, ...
        snrValues, ...
        Z, ...
        edgeVariable, ...
        checkEdges, ...
        variableEdges, ...
        maximumIterations, ...
        minimumLLR, ...
        maximumLLR)

    numberOfSNRPoints = numel(snrValues);

    BER = zeros(numberOfSNRPoints, 1);
    FER = zeros(numberOfSNRPoints, 1);
    frameErrorsAtSNR = zeros(numberOfSNRPoints, 1);

    puncturedLength = 2 * Z;

    transmittedLength = ...
        size(transmittedBitsAll, 2);

    fullCodewordLength = ...
        transmittedLength + puncturedLength;

    for snrIndex = 1:numberOfSNRPoints

        snrDB = snrValues(snrIndex);

        snrLinear = 10^(snrDB / 10);

        % BPSK symbols have unit energy.
        noiseVariance = 1 / snrLinear;
        noiseSigma = sqrt(noiseVariance);

        totalBitErrors = 0;
        totalFrameErrors = 0;

        for frameIndex = 1:numberOfFrames

            transmittedBits = double( ...
                transmittedBitsAll(frameIndex, :).');

            %% BPSK

            % bit 0 -> +1
            % bit 1 -> -1

            transmittedSymbols = ...
                1 - 2 * transmittedBits;

            %% AWGN

            receivedSymbols = transmittedSymbols + ...
                noiseSigma * randn(transmittedLength, 1);

            %% Floating-point channel LLR

            channelLLR = ...
                (2 / noiseVariance) * receivedSymbols;

            %% Six-bit quantization

            quantizedLLR = round(channelLLR);

            quantizedLLR(quantizedLLR > maximumLLR) = ...
                maximumLLR;

            quantizedLLR(quantizedLLR < minimumLLR) = ...
                minimumLLR;

            quantizedLLR = int16(quantizedLLR);

            %% Restore punctured positions

            fullLLR = zeros( ...
                fullCodewordLength, 1, 'int16');

            fullLLR(puncturedLength + 1:end) = ...
                quantizedLLR;

            %% Decode

            decodedFull = normalized_min_sum_decoder( ...
                fullLLR, ...
                edgeVariable, ...
                checkEdges, ...
                variableEdges, ...
                maximumIterations, ...
                minimumLLR, ...
                maximumLLR);

            decodedTransmitted = ...
                decodedFull(puncturedLength + 1:end);

            %% Compare with transmitted codeword

            errorVector = ...
                decodedTransmitted ~= uint8(transmittedBits);

            bitErrors = sum(errorVector);

            totalBitErrors = ...
                totalBitErrors + bitErrors;

            if bitErrors > 0
                totalFrameErrors = ...
                    totalFrameErrors + 1;
            end
        end

        BER(snrIndex) = ...
            totalBitErrors / ...
            (numberOfFrames * transmittedLength);

        FER(snrIndex) = ...
            totalFrameErrors / numberOfFrames;

        frameErrorsAtSNR(snrIndex) = ...
            totalFrameErrors;

        fprintf(['Z = %4d | SNR = %6.2f dB | ' ...
                 'BER = %.6e | FER = %.6f | ' ...
                 'Frame errors = %d/%d\n'], ...
                 Z, ...
                 snrDB, ...
                 BER(snrIndex), ...
                 FER(snrIndex), ...
                 totalFrameErrors, ...
                 numberOfFrames);
    end
end


%% ================================================================
% NORMALIZED MIN-SUM DECODER
%% ================================================================

function decodedBits = normalized_min_sum_decoder( ...
    channelLLR, ...
    edgeVariable, ...
    checkEdges, ...
    variableEdges, ...
    maximumIterations, ...
    minimumLLR, ...
    maximumLLR)

    numberOfVariables = numel(variableEdges);
    numberOfChecks = numel(checkEdges);
    numberOfEdges = numel(edgeVariable);

    % Check-node-to-variable messages
    checkMessage = zeros( ...
        numberOfEdges, 1, 'int16');

    decodedBits = uint8(channelLLR < 0);

    for iteration = 1:maximumIterations

        %% Variable-node extrinsic messages

        variableTotal = int32(channelLLR);

        for variableIndex = 1:numberOfVariables

            connectedEdges = ...
                variableEdges{variableIndex};

            if ~isempty(connectedEdges)

                variableTotal(variableIndex) = ...
                    variableTotal(variableIndex) + ...
                    sum(int32( ...
                        checkMessage(connectedEdges)));
            end
        end

        variableMessage = zeros( ...
            numberOfEdges, 1, 'int16');

        for edgeIndex = 1:numberOfEdges

            variableIndex = ...
                edgeVariable(edgeIndex);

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

            magnitudes = ...
                abs(int32(incomingMessages));

            totalSign = mod(sum(signs), 2);

            [minimumOne, minimumPosition] = ...
                min(magnitudes);

            if numel(magnitudes) > 1

                remainingMagnitudes = magnitudes;

                remainingMagnitudes( ...
                    minimumPosition) = intmax('int32');

                minimumTwo = ...
                    min(remainingMagnitudes);
            else
                minimumTwo = minimumOne;
            end

            for localEdgeIndex = 1:numel(edges)

                if localEdgeIndex == minimumPosition
                    outputMagnitude = minimumTwo;
                else
                    outputMagnitude = minimumOne;
                end

                % Normalization factor approximately 0.75:
                %
                % x - floor(x/4)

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

                newCheckMessage( ...
                    edges(localEdgeIndex)) = ...
                    saturate_signed( ...
                        outputValue, ...
                        minimumLLR, ...
                        maximumLLR);
            end
        end

        checkMessage = newCheckMessage;

        %% Posterior LLR

        posteriorLLR = int32(channelLLR);

        for variableIndex = 1:numberOfVariables

            connectedEdges = ...
                variableEdges{variableIndex};

            if ~isempty(connectedEdges)

                posteriorLLR(variableIndex) = ...
                    posteriorLLR(variableIndex) + ...
                    sum(int32( ...
                        checkMessage(connectedEdges)));
            end
        end

        posteriorLLR = saturate_signed( ...
            posteriorLLR, ...
            minimumLLR, ...
            maximumLLR);

        decodedBits = uint8(posteriorLLR < 0);

        % This script keeps all 25 iterations to reflect a fixed
        % maximum-iteration decoder. No early stopping is used.
    end
end


%% ================================================================
% BUILD BG1 TANNER GRAPH
%% ================================================================

function [edgeVariable, checkEdges, variableEdges] = ...
    build_bg1_edge_graph(Hshift, Z)

    [numberOfBlockRows, numberOfBlockColumns] = ...
        size(Hshift);

    numberOfChecks = ...
        numberOfBlockRows * Z;

    numberOfVariables = ...
        numberOfBlockColumns * Z;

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

                edgeCheck(edgeCounter) = ...
                    checkIndex;

                edgeVariable(edgeCounter) = ...
                    variableIndex;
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
% ESTIMATE SNR WHERE FER CROSSES TARGET
%% ================================================================

function estimatedSNR = estimate_snr_at_target_fer( ...
    snrValues, FER, targetFER)

    estimatedSNR = NaN;

    % FER normally decreases as SNR increases.
    % Search for adjacent points surrounding the target.

    for index = 1:numel(snrValues)-1

        firstFER = FER(index);
        secondFER = FER(index + 1);

        crossedTarget = ...
            (firstFER >= targetFER && ...
             secondFER <= targetFER) || ...
            (firstFER <= targetFER && ...
             secondFER >= targetFER);

        if crossedTarget

            firstSNR = snrValues(index);
            secondSNR = snrValues(index + 1);

            if firstFER == secondFER
                estimatedSNR = ...
                    (firstSNR + secondSNR) / 2;
            else
                % Linear interpolation in log10(FER), because FER
                % curves are normally displayed logarithmically.

                logFirstFER = log10(max(firstFER, realmin));
                logSecondFER = log10(max(secondFER, realmin));
                logTargetFER = log10(targetFER);

                estimatedSNR = firstSNR + ...
                    (logTargetFER - logFirstFER) * ...
                    (secondSNR - firstSNR) / ...
                    (logSecondFER - logFirstFER);
            end

            return;
        end
    end
end


%% ================================================================
% SIX-BIT SIGNED SATURATION
%% ================================================================

function outputValue = saturate_signed( ...
    inputValue, minimumValue, maximumValue)

    inputValue = int32(inputValue);

    inputValue(inputValue > maximumValue) = ...
        maximumValue;

    inputValue(inputValue < minimumValue) = ...
        minimumValue;

    outputValue = int16(inputValue);
end


%% ================================================================
% REMOVE BLANK ROWS OR COLUMNS FROM INPUT FILE
%% ================================================================

function output = remove_empty_rows_and_columns(input)

    output = input;

    output(all(isnan(output), 2), :) = [];
    output(:, all(isnan(output), 1)) = [];

    if any(isnan(output(:)))
        error(['The input file contains missing values inside ' ...
               'a frame.']);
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