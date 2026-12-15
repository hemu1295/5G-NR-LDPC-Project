%% Full LDPC Simulation using RTL Encoder Vectors
% Setup: BG1, Z=2, Rate 1/3 (44 info bits -> 132 codeword bits)
% Input: 'encoder_vectors_Vamsi.txt'
% Output: 'ldpc_llr_test_vectors.txt'

% 1. Simulation Parameters
ebno_db = 1.5;             % Testing point based on BG1 performance curves
rate = 1/3;                % 22/66
totalLinesPerFrame = 256;  % Your specific data packing requirement
scalingFactor = 4;         % To utilize the 6-bit range (-32 to 31)
filename_in = 'encoder_vectors_Vamsi.txt';
filename_out = 'ldpc_llr_test_vectors.txt';

% 2. Calculate Channel Noise (AWGN)
% SNR_linear = (Eb/No) * Rate
snr_linear = 10^((ebno_db + 10*log10(rate))/10);
sigma = sqrt(1 / (2 * snr_linear)); % For BPSK, sigma^2 = 1/(2*SNR)

% 3. Read and Parse RTL Vectors
textData = fileread(filename_in);
% Regex to extract bit strings from the OUT= field
outFields = regexp(textData, 'OUT=([01]+)', 'tokens');

numFrames = length(outFields);
fprintf('Found %d frames in %s. Starting simulation...\n', numFrames, filename_in);

fid = fopen(filename_out, 'w');
for f = 1:numFrames
    % Convert bit string to numeric array
    bitStr = outFields{f}{1};
    bits = double(bitStr) - '0'; % Converts '101' to [1 0 1]
    bits = bits(:); 
    N = length(bits); % Should be 132
    
    % --- Step A: BPSK Modulation (0 -> +1, 1 -> -1) ---
    s = 1 - 2*bits;
    
    % --- Step B: Add AWGN Noise ---
    noise = sigma * randn(N, 1);
    y = s + noise;
    
    % --- Step C: Compute LLR ---
    % Formula: LLR = (2 * y) / sigma^2
    llr_raw = (2 * y) / (sigma^2);
    
    % --- Step D: Scaling & 6-bit Quantization ---
    % Scaling logic: round(LLR * scale) clipped to [-32, 31]
    llr_quantized = round(llr_raw * scalingFactor);
    llr_quantized(llr_quantized < -32) = -32;
    llr_quantized(llr_quantized > 31) = 31;
    
    % --- Step E: Padding to 256 lines ---
    padding = zeros(totalLinesPerFrame - N, 1);
    frame_output = [llr_quantized; padding];
    
    % --- Step F: Write to File ---
    fprintf(fid, '%d\n', frame_output);
end

fclose(fid);
fprintf('Done! Generated %d frames in %s\n', numFrames, filename_out);
fprintf('Scaling Formula Used: LLR_fixed = clip(round( (2*y/sigma^2) * %d ), -32, 31)\n', scalingFactor);