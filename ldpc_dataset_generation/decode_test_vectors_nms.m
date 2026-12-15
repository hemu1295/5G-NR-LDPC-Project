clc;
clear;
close all;

%% ================================================================
% BG1 NORMALIZED MIN-SUM FILE DECODER
%
% Reads:
%   1. Transmitted-bit file
%   2. Quantized six-bit LLR file
%
% Produces:
%   - Decoded transmitted bits
%   - Bit errors per frame
%   - BER
%   - Frame errors
%   - FER
%   - Syndrome status
%   - Performance graphs
%
% Decoder settings modeled after intended RTL logic:
%   - Normalized Min-Sum
%   - alpha = 0.75
%   - correction: magnitude - floor(magnitude/4)
%   - signed six-bit values: -32 through 31
%   - maximum iterations: 25
%% ================================================================

%% Configuration

Z = 384;

transmittedFile = ...
    'transmitted_bits_Z384_middB_1000frames.txt';

llrFile = ...
    'llr_6bit_Z384_middB_1000frames.txt';

maxIterations = 25;

Kb = 22;
Mb = 46;
Nb = 68;

K = Kb * Z;
M = Mb * Z;
N = Nb * Z;

puncturedLength = 2 * Z;
transmittedLength = N - puncturedLength;

quantizationBits = 6;
minimumLLR = -2^(quantizationBits - 1);       % -32
maximumLLR =  2^(quantizationBits - 1) - 1;   % 31

fprintf('================================================\n');
fprintf('BG1 normalized Min-Sum file decoder\n');
fprintf('================================================\n');
fprintf('Z                       = %d\n', Z);
fprintf('Information length      = %d\n', K);
fprintf('Full codeword length    = %d\n', N);
fprintf('Punctured bits          = %d\n', puncturedLength);
fprintf('Transmitted length      = %d\n', transmittedLength);
fprintf('Maximum iterations      = %d\n', maxIterations);
fprintf('LLR range               = [%d,%d]\n', ...
    minimumLLR, maximumLLR);
fprintf('================================================\n\n');

%% ================================================================
% Read input files
%% ================================================================

if ~isfile(transmittedFile)
    error('Transmitted-bit file was not found: %s', transmittedFile);
end

if ~isfile(llrFile)
    error('LLR file was not found: %s', llrFile);
end

transmittedBitsAll = readmatrix(transmittedFile);
llrAll = readmatrix(llrFile);

if isempty(transmittedBitsAll)
    error('The transmitted-bit file is empty.');
end

if isempty(llrAll)
    error('The LLR file is empty.');
end

% Remove completely empty rows or columns that can result from formatting.

transmittedBitsAll = remove_empty_rows_and_columns( ...
    transmittedBitsAll);

llrAll = remove_empty_rows_and_columns(llrAll);

% Confirm integer input.

if any(transmittedBitsAll(:) ~= 0 & transmittedBitsAll(:) ~= 1)
    error('The transmitted file must contain only zeros and ones.');
end

if any(llrAll(:) < minimumLLR | llrAll(:) > maximumLLR)
    error('The LLR file contains values outside [%d,%d].', ...
        minimumLLR, maximumLLR);
end

[numberOfFramesBits, numberOfTransmittedBits] = ...
    size(transmittedBitsAll);

[numberOfFramesLLR, numberOfLLRs] = size(llrAll);

if numberOfFramesBits ~= numberOfFramesLLR
    error(['The files contain different frame counts.\n' ...
           'Transmitted file: %d frames\n' ...
           'LLR file: %d frames'], ...
           numberOfFramesBits, numberOfFramesLLR);
end

if numberOfTransmittedBits ~= transmittedLength
    error(['The transmitted file must contain %d values per frame, ' ...
           'but it contains %d.'], ...
           transmittedLength, numberOfTransmittedBits);
end

if numberOfLLRs ~= transmittedLength
    error(['The LLR file must contain %d values per frame, ' ...
           'but it contains %d.'], ...
           transmittedLength, numberOfLLRs);
end

numberOfFrames = numberOfFramesBits;

transmittedBitsAll = uint8(transmittedBitsAll);
llrAll = int16(llrAll);

fprintf('Files loaded successfully.\n');
fprintf('Frames found             = %d\n', numberOfFrames);
fprintf('Values per frame         = %d\n\n', transmittedLength);

%% ================================================================
% Build BG1 graph
%
% The decoder uses an edge list rather than a large dense H matrix.
% This is important for Z = 384.
%% ================================================================

fprintf('Building BG1 ILS0 Tanner graph...\n');

Hshift = bg1_ils0_shift_table();

[edgeVariable, checkEdges, variableEdges] = ...
    build_bg1_edge_graph(Hshift, Z);

numberOfEdges = numel(edgeVariable);

fprintf('Check nodes              = %d\n', M);
fprintf('Variable nodes           = %d\n', N);
fprintf('Graph edges              = %d\n\n', numberOfEdges);

%% ================================================================
% Allocate result arrays
%% ================================================================

decodedTransmittedAll = zeros( ...
    numberOfFrames, transmittedLength, 'uint8');

decodedFullAll = zeros( ...
    numberOfFrames, N, 'uint8');

bitErrorsPerFrame = zeros(numberOfFrames, 1);
frameError = false(numberOfFrames, 1);
syndromePassed = false(numberOfFrames, 1);
iterationsUsed = zeros(numberOfFrames, 1);

%% ================================================================
% Decode every frame
%% ================================================================

for frameIndex = 1:numberOfFrames

    %% Restore punctured positions

    % First 2Z bits were not transmitted.
    % An unknown punctured bit has LLR = 0.

    fullChannelLLR = zeros(N, 1, 'int16');

    fullChannelLLR(puncturedLength + 1:end) = ...
        llrAll(frameIndex, :).';

    %% Decode

    [decodedFull, iterationCount, syndromeOkay] = ...
        normalized_min_sum_decoder( ...
            fullChannelLLR, ...
            edgeVariable, ...
            checkEdges, ...
            variableEdges, ...
            maxIterations, ...
            minimumLLR, ...
            maximumLLR);

    %% Extract the transmitted part

    decodedTransmitted = ...
        decodedFull(puncturedLength + 1:end);

    referenceTransmitted = ...
        transmittedBitsAll(frameIndex, :).';

    %% Compare decoder result with transmitted bits

    errorVector = decodedTransmitted ~= referenceTransmitted;

    bitErrorsPerFrame(frameIndex) = sum(errorVector);

    frameError(frameIndex) = ...
        bitErrorsPerFrame(frameIndex) > 0;

    syndromePassed(frameIndex) = syndromeOkay;
    iterationsUsed(frameIndex) = iterationCount;

    decodedFullAll(frameIndex, :) = decodedFull.';
    decodedTransmittedAll(frameIndex, :) = ...
        decodedTransmitted.';

    if mod(frameIndex, 10) == 0 || frameIndex == numberOfFrames
        fprintf('Decoded %d of %d frames\n', ...
            frameIndex, numberOfFrames);
    end
end

%% ================================================================
% BER and FER
%% ================================================================

totalBits = numberOfFrames * transmittedLength;
totalBitErrors = sum(bitErrorsPerFrame);
numberOfFrameErrors = sum(frameError);

BER = totalBitErrors / totalBits;
FER = numberOfFrameErrors / numberOfFrames;

syndromePassRate = ...
    sum(syndromePassed) / numberOfFrames;

fprintf('\n================================================\n');
fprintf('DECODING RESULTS\n');
fprintf('================================================\n');
fprintf('Frames decoded           = %d\n', numberOfFrames);
fprintf('Compared bits            = %d\n', totalBits);
fprintf('Total bit errors         = %d\n', totalBitErrors);
fprintf('Frames with errors       = %d\n', numberOfFrameErrors);
fprintf('BER                      = %.10g\n', BER);
fprintf('FER                      = %.10g\n', FER);
fprintf('Syndrome pass rate       = %.6f\n', syndromePassRate);
fprintf('Average iterations       = %.3f\n', mean(iterationsUsed));
fprintf('================================================\n');

%% ================================================================
% Save decoder results
%% ================================================================

decodedFile = sprintf( ...
    'decoded_transmitted_bits_Z%d.txt', Z);

statisticsFile = sprintf( ...
    'decoder_statistics_Z%d.csv', Z);

write_comma_separated_file( ...
    decodedFile, decodedTransmittedAll);

statisticsTable = table( ...
    (1:numberOfFrames).', ...
    bitErrorsPerFrame, ...
    frameError, ...
    syndromePassed, ...
    iterationsUsed, ...
    'VariableNames', { ...
        'Frame', ...
        'BitErrors', ...
        'FrameError', ...
        'SyndromePassed', ...
        'Iterations'});

writetable(statisticsTable, statisticsFile);

fprintf('\nDecoded bits saved to:\n%s\n', decodedFile);

fprintf('\nPer-frame statistics saved to:\n%s\n', statisticsFile);

%% ================================================================
% Graph 1: Bit errors per frame
%% ================================================================

figure;

stem(1:numberOfFrames, bitErrorsPerFrame, ...
    'Marker', 'none');

xlabel('Frame number');
ylabel('Bit errors');
title(sprintf( ...
    'Bit errors per frame: Z = %d, BER = %.4g', ...
    Z, BER));

grid on;

%% ================================================================
% Graph 2: Cumulative BER
%% ================================================================

cumulativeBitErrors = cumsum(bitErrorsPerFrame);

cumulativeBits = ...
    (1:numberOfFrames).' * transmittedLength;

cumulativeBER = ...
    cumulativeBitErrors ./ cumulativeBits;

figure;

semilogy(1:numberOfFrames, ...
    max(cumulativeBER, realmin));

xlabel('Number of decoded frames');
ylabel('Cumulative BER');
title(sprintf('Cumulative BER: Z = %d', Z));

grid on;

%% ================================================================
% Graph 3: Cumulative FER
%% ================================================================

cumulativeFER = ...
    cumsum(frameError) ./ (1:numberOfFrames).';

figure;

plot(1:numberOfFrames, cumulativeFER);

xlabel('Number of decoded frames');
ylabel('Cumulative frame error rate');
title(sprintf( ...
    'Cumulative FER: Z = %d, final FER = %.4g', ...
    Z, FER));

grid on;

%% ================================================================
% Graph 4: LLR histogram
%% ================================================================

figure;

histogram(double(llrAll(:)), ...
    minimumLLR:maximumLLR + 1);

xlabel('Quantized LLR');
ylabel('Count');
title(sprintf('Six-bit channel LLR distribution: Z = %d', Z));

grid on;


%% ================================================================
% NORMALIZED MIN-SUM DECODER
%% ================================================================

function [decodedBits, iterations, syndromePassed] = ...
    normalized_min_sum_decoder( ...
        channelLLR, ...
        edgeVariable, ...
        checkEdges, ...
        variableEdges, ...
        maxIterations, ...
        minimumLLR, ...
        maximumLLR)

    numberOfVariables = numel(variableEdges);
    numberOfChecks = numel(checkEdges);
    numberOfEdges = numel(edgeVariable);

    % Check-to-variable messages.
    checkMessage = zeros(numberOfEdges, 1, 'int16');

    posteriorLLR = saturate_signed( ...
        int32(channelLLR), minimumLLR, maximumLLR);

    decodedBits = uint8(posteriorLLR < 0);

    syndromePassed = false;

    for iteration = 1:maxIterations

        %% ----------------------------------------------------------
        % Variable-to-check extrinsic values
        %% ----------------------------------------------------------

        variableTotal = int32(channelLLR);

        for variableIndex = 1:numberOfVariables

            connectedEdges = variableEdges{variableIndex};

            if ~isempty(connectedEdges)
                variableTotal(variableIndex) = ...
                    variableTotal(variableIndex) + ...
                    sum(int32(checkMessage(connectedEdges)));
            end
        end

        variableTotal = int32(saturate_signed( ...
            variableTotal, minimumLLR, maximumLLR));

        variableMessage = zeros( ...
            numberOfEdges, 1, 'int16');

        for edgeIndex = 1:numberOfEdges

            variableIndex = edgeVariable(edgeIndex);

            extrinsicValue = ...
                variableTotal(variableIndex) - ...
                int32(checkMessage(edgeIndex));

            variableMessage(edgeIndex) = saturate_signed( ...
                extrinsicValue, minimumLLR, maximumLLR);
        end

        %% ----------------------------------------------------------
        % Check-node update
        %
        % RTL-style normalization:
        %
        % normalizedMagnitude =
        %     magnitude - floor(magnitude/4)
        %% ----------------------------------------------------------

        newCheckMessage = zeros( ...
            numberOfEdges, 1, 'int16');

        for checkIndex = 1:numberOfChecks

            edges = checkEdges{checkIndex};

            if isempty(edges)
                continue;
            end

            incoming = int16(variableMessage(edges));

            signs = incoming < 0;
            magnitudes = abs(int32(incoming));

            overallSign = mod(sum(signs), 2);

            [minimumOne, minimumPosition] = min(magnitudes);

            if numel(magnitudes) > 1
                temporaryMagnitudes = magnitudes;
                temporaryMagnitudes(minimumPosition) = intmax('int32');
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

                % x - floor(x/4), equivalent to the RTL expression
                % min_val - (min_val >> 2)

                outputMagnitude = ...
                    outputMagnitude - ...
                    bitshift(outputMagnitude, -2);

                outputSign = xor( ...
                    logical(overallSign), ...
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

        checkMessage = newCheckMessage;

        %% ----------------------------------------------------------
        % Variable-node posterior update and hard decision
        %% ----------------------------------------------------------

        posterior = int32(channelLLR);

        for variableIndex = 1:numberOfVariables

            connectedEdges = variableEdges{variableIndex};

            if ~isempty(connectedEdges)
                posterior(variableIndex) = ...
                    posterior(variableIndex) + ...
                    sum(int32(checkMessage(connectedEdges)));
            end
        end

        posteriorLLR = saturate_signed( ...
            posterior, minimumLLR, maximumLLR);

        % Negative LLR favors bit one.
        decodedBits = uint8(posteriorLLR < 0);

        %% Syndrome test

        syndromePassed = check_syndrome( ...
            decodedBits, edgeVariable, checkEdges);

        iterations = iteration;

        % Keep this disabled to reproduce a fixed 25-iteration decoder.
        %
        % To enable early termination, uncomment:
        %
        % if syndromePassed
        %     break;
        % end
    end
end


%% ================================================================
% SYNDROME CHECK
%% ================================================================

function passed = check_syndrome( ...
    decodedBits, edgeVariable, checkEdges)

    passed = true;

    for checkIndex = 1:numel(checkEdges)

        edges = checkEdges{checkIndex};

        connectedVariables = edgeVariable(edges);

        parityValue = mod( ...
            sum(double(decodedBits(connectedVariables))), 2);

        if parityValue ~= 0
            passed = false;
            return;
        end
    end
end


%% ================================================================
% BUILD BG1 EDGE GRAPH
%% ================================================================

function [edgeVariable, checkEdges, variableEdges] = ...
    build_bg1_edge_graph(Hshift, Z)

    [numberOfBlockRows, numberOfBlockColumns] = ...
        size(Hshift);

    numberOfChecks = numberOfBlockRows * Z;
    numberOfVariables = numberOfBlockColumns * Z;

    nonzeroBlocks = sum(Hshift(:) >= 0);
    estimatedEdges = nonzeroBlocks * Z;

    edgeVariable = zeros(estimatedEdges, 1);
    edgeCheck = zeros(estimatedEdges, 1);

    edgeCounter = 0;

    for blockRow = 1:numberOfBlockRows

        for blockColumn = 1:numberOfBlockColumns

            shiftValue = Hshift(blockRow, blockColumn);

            if shiftValue < 0
                continue;
            end

            shiftValue = mod(shiftValue, Z);

            for localRow = 0:Z-1

                % Must use the same circulant orientation as the encoder:
                % circshift(eye(Z), [0, shiftValue])

                localColumn = mod(localRow + shiftValue, Z);

                checkIndex = ...
                    (blockRow - 1) * Z + localRow + 1;

                variableIndex = ...
                    (blockColumn - 1) * Z + localColumn + 1;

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
        @(x) {x}, ...
        {[]});

    variableEdges = accumarray( ...
        edgeVariable, ...
        (1:edgeCounter).', ...
        [numberOfVariables, 1], ...
        @(x) {x}, ...
        {[]});
end


%% ================================================================
% SIGNED SATURATION
%% ================================================================

function output = saturate_signed( ...
    inputValue, minimumValue, maximumValue)

    inputValue = int32(inputValue);

    inputValue(inputValue > maximumValue) = maximumValue;
    inputValue(inputValue < minimumValue) = minimumValue;

    output = int16(inputValue);
end


%% ================================================================
% REMOVE EMPTY FILE ROWS AND COLUMNS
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


%% ================================================================
% WRITE ONE FRAME PER LINE
%% ================================================================

function write_comma_separated_file(fileName, data)

    fileID = fopen(fileName, 'w');

    if fileID == -1
        error('Could not create file: %s', fileName);
    end

    cleanupObject = onCleanup(@() fclose(fileID));

    [numberOfFrames, valuesPerFrame] = size(data);

    for frame = 1:numberOfFrames

        fprintf(fileID, '%d', data(frame, 1));

        for value = 2:valuesPerFrame
            fprintf(fileID, ',%d', data(frame, value));
        end

        fprintf(fileID, '\n');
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