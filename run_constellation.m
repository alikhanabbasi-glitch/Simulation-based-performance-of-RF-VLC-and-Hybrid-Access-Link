   clear; clc; close all;

params = config3();

%% Satellite sweep
satList = [5 8 9 10 15 20 30];
runs = 10;

%% Result arrays
throughput   = zeros(size(satList));
delay        = zeros(size(satList));
PDR          = zeros(size(satList));
PLR          = zeros(size(satList));
availability = zeros(size(satList));
overflow     = zeros(size(satList));
channel      = zeros(size(satList));

%% Std deviation arrays (for error bars)
th_std  = zeros(size(satList));
d_std   = zeros(size(satList));
pdr_std = zeros(size(satList));

%% Same color
clr = [0.45 0.72 0.95];

for i = 1:length(satList)

    params.numSatellites = satList(i);

    %% Temporary arrays
    th_temp  = zeros(runs,1);
    d_temp   = zeros(runs,1);
    pdr_temp = zeros(runs,1);
    plr_temp = zeros(runs,1);
    av_temp  = zeros(runs,1);
    ov_temp  = zeros(runs,1);
    ch_temp  = zeros(runs,1);

    for r = 1:runs

        rng(r);

        % 1 = RF only
        % 2 = VLC only
        % 3 = Hybrid
        results = simulate_network(params,3);

        th_temp(r)  = results.throughput;
        d_temp(r)   = results.propDelay * 1000;   % ms
        pdr_temp(r) = results.PDR;
        plr_temp(r) = results.PLR;
        av_temp(r)  = results.availability;
        ov_temp(r)  = results.overflowLoss;
        ch_temp(r)  = results.channelLoss;

    end

    %% Mean values
    throughput(i)   = mean(th_temp);
    delay(i)        = mean(d_temp);
    PDR(i)          = mean(pdr_temp);
    PLR(i)          = mean(plr_temp);
    availability(i) = mean(av_temp);
    overflow(i)     = mean(ov_temp);
    channel(i)      = mean(ch_temp);

    %% Standard deviation
    th_std(i)  = std(th_temp);
    d_std(i)   = std(d_temp);
    pdr_std(i) = std(pdr_temp);

end

%% ==================================================
% Figure 1: Throughput vs Satellites
%% ==================================================
figure('Color','w');

errorbar(satList,throughput,th_std,'-o',...
    'LineWidth',2,...
    'Color',clr,...
    'MarkerFaceColor',clr,...
    'MarkerSize',8);

xlabel('Number of Satellites');
ylabel('Throughput (bps)');
title('Impact of Satellite Count on Throughput');
grid on; box on;

%% ==================================================
% Figure 2: Propagation Delay vs Satellites
%% ==================================================
figure('Color','w');

errorbar(satList,delay,d_std,'-o',...
    'LineWidth',2,...
    'Color',clr,...
    'MarkerFaceColor',clr,...
    'MarkerSize',8);

xlabel('Number of Satellites');
ylabel('Propagation Delay (ms)');
title('Impact of Satellite Count on Delay');
grid on; box on;

%% ==================================================
% Figure 3: PDR vs Satellites
%% ==================================================
figure('Color','w');

errorbar(satList,PDR,pdr_std,'-o',...
    'LineWidth',2,...
    'Color',clr,...
    'MarkerFaceColor',clr,...
    'MarkerSize',8);

xlabel('Number of Satellites');
ylabel('Packet Delivery Ratio');
title('Impact of Satellite Count on PDR');
grid on; box on;

%% ==================================================
% Figure 4: PLR vs Satellites
%% ==================================================
figure('Color','w');

plot(satList,PLR,'-o',...
    'LineWidth',2,...
    'Color',clr,...
    'MarkerFaceColor',clr,...
    'MarkerSize',8);

xlabel('Number of Satellites');
ylabel('Packet Loss Ratio');
title('Impact of Satellite Count on PLR');
grid on; box on;

%% ==================================================
% Figure 5: Availability vs Satellites
%% ==================================================
figure('Color','w');

plot(satList,availability,'-o',...
    'LineWidth',2,...
    'Color',clr,...
    'MarkerFaceColor',clr,...
    'MarkerSize',8);

xlabel('Number of Satellites');
ylabel('Link Availability');
title('Impact of Satellite Count on Availability');
grid on; box on;

%% ==================================================
% Figure 6: Overflow Loss vs Channel Loss
%% ==================================================
figure('Color','w');

plot(satList,overflow,'-o',...
    'LineWidth',2,...
    'MarkerSize',8);
hold on;

plot(satList,channel,'-s',...
    'LineWidth',2,...
    'MarkerSize',8);

xlabel('Number of Satellites');
ylabel('Loss Ratio');
title('Overflow Loss vs Channel Loss');
legend('Overflow Loss','Channel Loss','Location','best');
grid on; box on;

