% Simulation Parameters
totalTime = 24 * 60; % Total time for simulation in minutes (24 hours)
dataGenerationInterval = 10; % average 15min % Data generation interval in minutes
numSatellites = 6;

% Satellite properties initialization
satellites = struct('Period', zeros(1, numSatellites), ...
                    'VisibilityTime', zeros(1, numSatellites), ...
                    'Bandwidths', zeros(4, numSatellites));

% Assign properties to each satellite
for i = 1:numSatellites
    satellites.Period(i) = randi([90, 120]);  % Assign random orbital period (in minutes) 
    satellites.VisibilityTime(i) = rand(1)*2 + 8; % randi([2, 10]);  % Assign random visibility time (in minutes)
    satellites.Bandwidths(:, i) = randi([20, 200], 1, 4);  %Assign 4 random bandwidths (in MHz)
end

% Display the satellite properties
%disp(satellites)

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Initialize time tracking
time = 0; % Start time
dataTimes = 0:dataGenerationInterval:totalTime; % Times when data is generated

% Initialize arrays to store results
dataSizes = zeros(1, length(dataTimes)); % Data sizes
chosenBandwidths = zeros(1, length(dataTimes)); % Chosen bandwidths for each data generation
nextSatelliteTimes = zeros(1, length(dataTimes)); % Time to next satellite
remainingVisibilityTimes = zeros(1, length(dataTimes)); % Remaining visibility time

rem_time_threshold = dataGenerationInterval/4;

cnt=0; cntr=0;
% Simulation loop
for i = 1:length(dataTimes)
    time = dataTimes(i); % Current time

    % Update satellite bandwidths at each data generation interval
    for j = 1:numSatellites
        satellites.Bandwidths(:, j) = randi([20, 200], 1, 4);  % Update 4 random bandwidths
    end

    % Find the satellite that will be visible next and its remaining visibility time
    [visibleSatelliteIndex, nextSatelliteTime, remainingVisibilityTime] = findNextSatellite(time, satellites);
    
    % Determine if a satellite is visible and choose the smallest 
    if visibleSatelliteIndex > 0
        satellites.Bandwidths = sort(satellites.Bandwidths,1);
        %chosenBandwidths = min(satellites.Bandwidths(:, visibleSatelliteIndex));
        current_bwp_list = satellites.Bandwidths(:, visibleSatelliteIndex);
        current_bwp = current_bwp_list(1);  
        tx_time = Time2Transmit(current_bwp_list); 
    else
        chosenBandwidths(i) = 0; % No satellite is visible
        tx_time = NaN;
    end
    
    k=1; 
    while (tx_time(k)>remainingVisibilityTime)
       cnt=cnt+1;
       remainingVisibilityTime = remainingVisibilityTime - tx_time(k);
       k=k+1;
       current_bwp = current_bwp_list(k);
    end

    cntr=0;
    retransmit = 1;
    while (retransmit == 1)
        cntr=cntr+1;
        retransmit = generateBinaryOutput();
        remainingVisibilityTime = remainingVisibilityTime - tx_time(k);
    end

    k=1; 
    while (tx_time(k)>remainingVisibilityTime)
       cnt=cnt+1;
       remainingVisibilityTime = remainingVisibilityTime - tx_time(k);
       k=k+1;
       current_bwp = current_bwp_list(k);
    end

%%%%%%%%%%%%

    % Store results
    nextSatelliteTimes(i) = nextSatelliteTime;
    remainingVisibilityTimes(i) = remainingVisibilityTime;
end

% Display the results
disp('Data Sizes (kB):')
disp(dataSizes)
disp('Time to Next Satellite (min):')
disp(nextSatelliteTimes)
disp('Remaining Visibility Time (min):')
disp(remainingVisibilityTimes)

% Function to find the next satellite and its remaining visibility time
function [visibleSatelliteIndex, nextSatelliteTime, remainingVisibilityTime] = findNextSatellite(currentTime, satellites)
    numSatellites = length(satellites.Period);
    minTimeToNextSatellite = inf;
    currentVisibilityTime = 0;
    visibleSatelliteIndex = 0;
    maxRemainingVisibilityTime = 0;

    for j = 1:numSatellites
        period = satellites.Period(j);
        visibilityTime = satellites.VisibilityTime(j);
        
        % Calculate time since last visibility started
        timeSinceLastVisibilityStart = mod(currentTime, period);

        % Calculate remaining visibility time
        remainingVisibilityTime = visibilityTime - timeSinceLastVisibilityStart;

        % Check if the satellite is currently visible and has the maximum remaining visibility time
        if remainingVisibilityTime > 0 && remainingVisibilityTime > maxRemainingVisibilityTime
            maxRemainingVisibilityTime = remainingVisibilityTime;
            visibleSatelliteIndex = j;
        end

        % Calculate remaining visibility time
        if timeSinceLastVisibilityStart < visibilityTime
            currentVisibilityTime = max(currentVisibilityTime, visibilityTime - timeSinceLastVisibilityStart);
        end

        % Calculate time to next satellite's visibility
        timeToNextSatellite = period - timeSinceLastVisibilityStart;
        if timeToNextSatellite < minTimeToNextSatellite
            minTimeToNextSatellite = timeToNextSatellite;
        end
    end

    nextSatelliteTime = minTimeToNextSatellite;
    remainingVisibilityTime = currentVisibilityTime;
end

% function tx_time = Time2Transmit(bw)
% % 1. Generates random data between 1-30 kB 
% % 2. Calculates SNR according to spesific PDF
% % 3. Estimates the required transmission time for given bandwidth for generated data
% 
% data_size = randi([1, 30]); % Generate random data size in kB
% data_size = data_size*1024*8; % Convert kB to bits
% 
% lambda = .5; % This value should be determined from the PDF's shape (exponential PDF)
% U = rand(); % Generate a uniform random number
% SNR = -log(1 - U)/lambda; % Inverse transform sampling
% 
% bw = bw*1e6; % Convert MHz to Hz
% data_rate = bw*log2(1+SNR);
% 
% tx_time = data_size/data_rate; % in seconds
% end


