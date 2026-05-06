 function results = simulate_network(params, mode)

%% Generate clients
clients = zeros(params.numClients,3);

for i = 1:params.numClients
    theta = 2*pi*rand;
    phi   = pi*rand;

    x = params.earthRadius * sin(phi)*cos(theta);
    y = params.earthRadius * sin(phi)*sin(theta);
    z = params.earthRadius * cos(phi);

    clients(i,:) = [x y z];
end

%% Initialize variables
queues  = zeros(params.numClients,1);
delays  = zeros(params.numClients,1);
snr_dB  = zeros(params.numClients,1);
vlc_ok  = zeros(params.numClients,1);
prevSat = zeros(params.numClients,1);

totalPackets     = 0;
deliveredPackets = 0;
droppedPackets   = 0;

overflowDrops = 0;
channelDrops  = 0;

totalDelaySum   = 0;
totalPropDelay  = 0;
totalQueueDelay = 0;

totalLinks    = 0;
activeLinks   = 0;
handoverCount = 0;

%% Simulation loop
for t = 0:params.timeStep:params.simTime

    satPos = orbit_model(params,t);

    %% Step 1: Distance + Delay + RF + VLC
    for c = 1:params.numClients

        minDist = inf;
        bestSat = 1;

        for s = 1:params.numSatellites
            d = distance_calc(clients(c,:), satPos(s,:));

            if d < minDist
                minDist = d;
                bestSat = s;
            end
        end

        delay = propagation_delay(minDist, params);

        if prevSat(c) ~= 0 && prevSat(c) ~= bestSat
            handoverCount = handoverCount + 1;
            delay = delay + 0.005;
        end

        delays(c) = delay;
        prevSat(c) = bestSat;

        snr_dB(c) = rf_channel(minDist, params);
        vlc_ok(c) = vlc_channel(minDist, params);

        totalLinks = totalLinks + 1;

        if (snr_dB(c) >= params.snrThreshold) || (vlc_ok(c) == 1)
            activeLinks = activeLinks + 1;
        end
    end

    %% Step 2: Packet + Queue + Transmission
    for c = 1:params.numClients

        %% Packet arrival
        newPackets = params.packetRate;

        if queues(c) + newPackets > params.maxQueue
            extra = queues(c) + newPackets - params.maxQueue;

            overflowDrops = overflowDrops + extra;
            droppedPackets = droppedPackets + extra;

            queues(c) = params.maxQueue;
        else
            queues(c) = queues(c) + newPackets;
        end

        %% Multiple packet transmission
        maxService = params.serviceRate;
        served = min(queues(c), maxService);

        for k = 1:served

            totalPackets = totalPackets + 1;
            queueDelay = queues(c) * params.timeStep;

            success = 0;

            % ==========================
            % RF / VLC / HYBRID (FIXED)
            % ==========================

            if mode == 1   % RF

                margin = snr_dB(c) - params.snrThreshold;
                prob = 1 / (1 + exp(-0.7 * margin));

                if rand < prob
                    success = 1;
                end

            elseif mode == 2   % VLC

                if vlc_ok(c) == 1
                    prob_vlc = 0.85;
                else
                    prob_vlc = 0.15;
                end

                if rand < prob_vlc
                    success = 1;
                end

            else   % HYBRID

                % VLC part
                if vlc_ok(c) == 1
                    prob_vlc = 0.85;
                else
                    prob_vlc = 0.15;
                end

                % RF part
                margin = snr_dB(c) - params.snrThreshold;
                prob_rf = 1 / (1 + exp(-0.7 * margin));

                % Combine probability
                prob_total = 1 - (1 - prob_vlc)*(1 - prob_rf);

                if rand < prob_total
                    success = 1;
                end

            end

            % ==========================

            if success == 1
                queues(c) = queues(c) - 1;
                deliveredPackets = deliveredPackets + 1;

                totalPropDelay  = totalPropDelay + delays(c);
                totalQueueDelay = totalQueueDelay + queueDelay;
                totalDelaySum   = totalDelaySum + delays(c) + queueDelay;

            else
                channelDrops = channelDrops + 1;
                droppedPackets = droppedPackets + 1;
            end

        end

    end

end

%% Final Results
simDuration = params.simTime * params.timeStep;

results.throughput = ...
    (deliveredPackets * params.packetSize) / simDuration;

if deliveredPackets > 0
    results.avgDelay   = totalDelaySum / deliveredPackets;
    results.propDelay  = totalPropDelay / deliveredPackets;
    results.queueDelay = totalQueueDelay / deliveredPackets;
    results.totalDelay = results.propDelay + results.queueDelay;
else
    results.avgDelay   = 0;
    results.propDelay  = 0;
    results.queueDelay = 0;
    results.totalDelay = 0;
end

if totalPackets > 0
    results.PDR = deliveredPackets / totalPackets;
    results.PLR = 1 - results.PDR;

    results.overflowLoss = overflowDrops / totalPackets;
    results.channelLoss  = channelDrops / totalPackets;
else
    results.PDR = 0;
    results.PLR = 0;
    results.overflowLoss = 0;
    results.channelLoss = 0;
end

if totalLinks > 0
    results.availability = activeLinks / totalLinks;
else
    results.availability = 0;
end

results.totalPackets     = totalPackets;
results.deliveredPackets = deliveredPackets;
results.droppedPackets   = droppedPackets;
results.overflowDrops    = overflowDrops;
results.channelDrops     = channelDrops;
results.handover         = handoverCount;

end