function params = config3()

params.numSatellites = 10;
params.numClients = 100;

params.simTime = 200;
params.timeStep = 1;

% Packet parameters
params.packetRate = 2;        % packets per time step
params.packetSize = 1000;     % bits
params.maxQueue = 10;         % buffer size

% NEW: service capacity
params.serviceRate = 2;       % <-- ADD THIS

% Physical parameters
params.earthRadius = 6371e3;
params.altitude = 1000e3;
params.c = 3e8;
params.mu = 3.986e14;

% ===============================
% RF PARAMETERS
% ===============================

params.frequency = 2e9;

params.txPower = 100;
params.txGain = 15;
params.rxGain = 15;

params.bandwidth = 1e6;
params.temperature = 290;
params.k = 1.38e-23;

params.snrThreshold = 10;

% ===============================
% VLC PARAMETERS
% ===============================

params.vlcPower = 5;
params.vlcThreshold = -140;

params.vlcFOV = 60;
params.blockageProb = 0.35;