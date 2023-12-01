function tx_time = Time2Transmit(bw)
% 1. Generates random data between 1-30 kB 
% 2. Calculates SNR according to spesific PDF
% 3. Estimates the required transmission time for given bandwidth for generated data

data_size = randi([1, 30]); % Generate random data size in kB
data_size = data_size*1024*8; % Convert kB to bits

lambda = .5; % This value should be determined from the PDF's shape (exponential PDF)
U = rand(); % Generate a uniform random number
SNR = -log(1 - U)/lambda; % Inverse transform sampling

bw = bw*1e6; % Convert MHz to Hz
data_rate = bw*log2(1+SNR);

tx_time = data_size./data_rate; % in seconds
end