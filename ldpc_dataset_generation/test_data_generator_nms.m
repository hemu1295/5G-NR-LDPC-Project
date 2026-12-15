clc;
clear;
close all;

%% ================================================================
% BG1 ILS0 CUSTOM LDPC TEST-VECTOR GENERATOR
%
% Output:
%   1. transmitted_bits_Z2_10dB_1000frames.txt
%   2. llr_6bit_Z2_10dB_1000frames.txt
%
% Configuration:
%   Base graph       : BG1
%   Lifting size     : Z = 2
%   Information bits : K = 22Z = 44
%   Full codeword    : 68Z = 136
%   Punctured bits   : First 2Z = 4 bits
%   Transmitted bits : 66Z = 132
%   Number of frames : 1000
%   SNR              : 10 dB
%   LLR width        : Signed 6-bit [-32,31]
%% ================================================================

rng(1, 'twister');

%% User settings

Z = 384;
numFrames = 1000;
snrDB = -0.018;

Kb = 22;
Mb = 46;
Nb = 68;

K = Kb * Z;             % 44 information bits
Nfull = Nb * Z;         % 136 full codeword bits
E = (Nb - 2) * Z;       % 132 transmitted bits

llrBits = 6;
llrMin = -2^(llrBits - 1);       % -32
llrMax =  2^(llrBits - 1) - 1;   % 31

fprintf('============================================\n');
fprintf('Custom BG1 ILS0 test-vector generator\n');
fprintf('============================================\n');
fprintf('Z                  = %d\n', Z);
fprintf('Frames             = %d\n', numFrames);
fprintf('SNR                 = %.1f dB\n', snrDB);
fprintf('Information bits   = %d per frame\n', K);
fprintf('Full codeword bits = %d per frame\n', Nfull);
fprintf('Transmitted bits   = %d per frame\n', E);
fprintf('LLR range          = [%d,%d]\n', llrMin, llrMax);
fprintf('============================================\n\n');

%% ================================================================
% Create custom BG1 ILS0 binary parity-check matrix
%% ================================================================

Hshift = bg1_ils0_shift_table();

H = build_qc_parity_check_matrix(Hshift, Z);

% First 22Z columns are systematic.
Hs = H(:, 1:K);

% Remaining 46Z columns are parity.
Hp = H(:, K+1:end);

if size(Hp, 1) ~= size(Hp, 2)
    error('Parity submatrix Hp must be square.');
end

fprintf('Calculating inverse of the parity submatrix over GF(2)...\n');

HpInverse = gf2_inverse(Hp);

fprintf('Parity submatrix inverse calculated successfully.\n\n');

%% ================================================================
% Allocate test-vector storage
%% ================================================================

transmittedBitsAll = zeros(numFrames, E, 'uint8');
llrAll = zeros(numFrames, E, 'int8');

%% ================================================================
% AWGN settings
%
% BPSK:
%   bit 0 -> +1
%   bit 1 -> -1
%
% SNR definition:
%   SNR = Es / noiseVariance
%
% Channel LLR:
%   LLR = 2*y/noiseVariance
%% ================================================================

snrLinear = 10^(snrDB / 10);

noiseVariance = 1 / snrLinear;
noiseSigma = sqrt(noiseVariance);

fprintf('Noise variance = %.8f\n', noiseVariance);
fprintf('Noise sigma    = %.8f\n\n', noiseSigma);

%% ================================================================
% Generate frames
%% ================================================================

for frameIndex = 1:numFrames

    %% 1. Generate random information bits

    informationBits = uint8(randi([0 1], K, 1));

    %% 2. Custom systematic LDPC encoding
    %
    % Hs*u + Hp*p = 0 over GF(2)
    %
    % Therefore:
    %
    % Hp*p = Hs*u
    % p    = inverse(Hp)*Hs*u

    syndromeFromInformation = mod( ...
        Hs * double(informationBits), 2);

    parityBits = mod( ...
        HpInverse * syndromeFromInformation, 2);

    parityBits = uint8(parityBits);

    fullCodeword = [
        informationBits
        parityBits
    ];

    %% 3. Verify custom encoder output

    syndrome = mod(H * double(fullCodeword), 2);

    if any(syndrome)
        error('Encoder syndrome failed at frame %d.', frameIndex);
    end

    %% 4. Puncture first 2Z bits
    %
    % For Z = 2:
    %   First 4 full-codeword bits are removed.
    %
    % Full codeword:
    %   positions 1 through 136
    %
    % Transmitted codeword:
    %   positions 5 through 136

    transmittedBits = fullCodeword(2 * Z + 1:end);

    if numel(transmittedBits) ~= E
        error('Incorrect transmitted length at frame %d.', frameIndex);
    end

    %% 5. BPSK modulation
    %
    % 0 -> +1
    % 1 -> -1

    txSymbols = 1 - 2 * double(transmittedBits);

    %% 6. AWGN channel

    noise = noiseSigma * randn(E, 1);

    rxSymbols = txSymbols + noise;

    %% 7. Calculate channel LLRs
    %
    % Positive LLR favors bit 0.
    % Negative LLR favors bit 1.

    llrFloat = (2 / noiseVariance) * rxSymbols;

    %% 8. Round and saturate to signed 6-bit

    llrInteger = round(llrFloat);

    llrInteger(llrInteger > llrMax) = llrMax;
    llrInteger(llrInteger < llrMin) = llrMin;

    llrQuantized = int8(llrInteger);

    %% 9. Store frame

    transmittedBitsAll(frameIndex, :) = transmittedBits.';
    llrAll(frameIndex, :) = llrQuantized.';

    %% Progress

    if mod(frameIndex, 100) == 0
        fprintf('Generated %d of %d frames\n', ...
            frameIndex, numFrames);
    end
end

%% ================================================================
% Output files
%% ================================================================

transmittedFile = ...
    'transmitted_bits_Z384_middB_1000frames.txt';

llrFile = ...
    'llr_6bit_Z384_middB_1000frames.txt';

write_comma_separated_file( ...
    transmittedFile, transmittedBitsAll);

write_comma_separated_file( ...
    llrFile, llrAll);

%% ================================================================
% Final checks
%% ================================================================

fprintf('\n============================================\n');
fprintf('Generation completed\n');
fprintf('============================================\n');

fprintf('Frames                    = %d\n', numFrames);
fprintf('Transmitted bits/frame    = %d\n', E);
fprintf('LLR values/frame          = %d\n', E);
fprintf('Minimum generated LLR     = %d\n', min(llrAll(:)));
fprintf('Maximum generated LLR     = %d\n', max(llrAll(:)));

fprintf('\nTransmitted-bits file:\n');
fprintf('%s\n', transmittedFile);

fprintf('\n6-bit LLR file:\n');
fprintf('%s\n', llrFile);

fprintf('============================================\n');


%% ================================================================
% FUNCTION: BUILD QC PARITY-CHECK MATRIX
%% ================================================================

function H = build_qc_parity_check_matrix(Hshift, Z)

    [Mb, Nb] = size(Hshift);

    H = zeros(Mb * Z, Nb * Z);

    identityZ = eye(Z);

    for row = 1:Mb

        rowIndices = (row - 1) * Z + (1:Z);

        for column = 1:Nb

            shift = Hshift(row, column);

            if shift >= 0

                columnIndices = ...
                    (column - 1) * Z + (1:Z);

                shiftModuloZ = mod(shift, Z);

                circulantBlock = circshift( ...
                    identityZ, ...
                    [0, shiftModuloZ]);

                H(rowIndices, columnIndices) = ...
                    circulantBlock;
            end
        end
    end

    H = mod(H, 2);
end


%% ================================================================
% FUNCTION: GF(2) MATRIX INVERSE
%% ================================================================

function inverseMatrix = gf2_inverse(inputMatrix)

    inputMatrix = mod(double(inputMatrix), 2);

    [numberOfRows, numberOfColumns] = size(inputMatrix);

    if numberOfRows ~= numberOfColumns
        error('GF(2) inverse requires a square matrix.');
    end

    n = numberOfRows;

    % Correct: horizontal augmentation [A | I]
    augmentedMatrix = [inputMatrix, eye(n)];

    for pivotColumn = 1:n

        pivotRowRelative = find( ...
            augmentedMatrix(pivotColumn:n, pivotColumn), ...
            1, 'first');

        if isempty(pivotRowRelative)
            error(['Parity submatrix is singular over GF(2). ' ...
                   'No pivot found in column %d.'], pivotColumn);
        end

        pivotRow = pivotRowRelative + pivotColumn - 1;

        % Swap rows when required
        if pivotRow ~= pivotColumn
            temporaryRow = augmentedMatrix(pivotColumn, :);
            augmentedMatrix(pivotColumn, :) = ...
                augmentedMatrix(pivotRow, :);
            augmentedMatrix(pivotRow, :) = temporaryRow;
        end

        % Eliminate this column from all other rows
        for row = 1:n

            if row ~= pivotColumn && ...
                    augmentedMatrix(row, pivotColumn) == 1

                augmentedMatrix(row, :) = mod( ...
                    augmentedMatrix(row, :) + ...
                    augmentedMatrix(pivotColumn, :), 2);
            end
        end
    end

    % Extract A inverse from [I | A^-1]
    inverseMatrix = augmentedMatrix(:, n+1:end);
    inverseMatrix = mod(inverseMatrix, 2);

    % Safety check
    if any(any(mod(inputMatrix * inverseMatrix, 2) ~= eye(n)))
        error('GF(2) inverse verification failed.');
    end
end


%% ================================================================
% FUNCTION: WRITE ONE FRAME PER LINE
%
% Transmitted-bit example:
%   0,1,1,0,0,...
%
% LLR example:
%   31,-32,-27,29,31,...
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


%% ================================================================
% FUNCTION: BG1 ILS0 SHIFT TABLE
%
% Rows and columns in the RTL are zero-based.
% MATLAB indexing is one-based.
%
% -1 means that the QC block is all zeros.
%% ================================================================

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