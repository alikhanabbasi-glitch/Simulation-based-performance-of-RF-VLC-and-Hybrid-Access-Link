 clc; clear; close all;

%% STEP 1: Load range
loadList = 0.5:0.25:3;

%% STEP 2: Initialize arrays
T_RF  = zeros(size(loadList));
T_VLC = zeros(size(loadList));
T_HY  = zeros(size(loadList));

%% STEP 3: Config
params = config3;
params.snrThreshold = 8;

%% STEP 4
runs = 20;
for i = 1:length(loadList)
    params.packetRate = loadList(i);
    tempRF = 0; tempVLC = 0; tempHY = 0;
    for r = 1:runs
        out1 = simulate_network(params, 1); % RF
        out2 = simulate_network(params, 2); % VLC
        out3 = simulate_network(params, 3); % Hybrid
        tempRF  = tempRF  + out1.throughput;
        tempVLC = tempVLC + out2.throughput;
        tempHY  = tempHY  + out3.throughput;
    end
    T_RF(i)  = (tempRF  / runs) / 1000;
    T_VLC(i) = (tempVLC / runs) / 1000;
    T_HY(i)  = (tempHY  / runs) / 1000;
end

%% STEP 5
T_RF  = smoothdata(T_RF,  'loess', 5);
T_VLC = smoothdata(T_VLC, 'loess', 5);
T_HY  = smoothdata(T_HY,  'loess', 5);

%% STEP 6
bgColor  = [1.00 1.00 1.00];   
rfColor  = [0.00 0.45 0.74];   
vlcColor = [0.13 0.70 0.43];   
hybColor = [0.93 0.40 0.07];   

fig = figure('Color', bgColor, 'Position', [100 80 1100 560]);
ax  = axes('Parent', fig);

% --- Plot lines: dashed + circle markers ---
plot(ax, loadList, T_RF,  '--o', ...
    'LineWidth', 2, 'MarkerSize', 9, ...
    'Color', rfColor,  'MarkerFaceColor', rfColor,  'MarkerEdgeColor', bgColor);
hold(ax, 'on');

plot(ax, loadList, T_VLC, '--o', ...
    'LineWidth', 2, 'MarkerSize', 9, ...
    'Color', vlcColor, 'MarkerFaceColor', vlcColor, 'MarkerEdgeColor', bgColor);

plot(ax, loadList, T_HY,  '--o', ...
    'LineWidth', 2.5, 'MarkerSize', 11, ...
    'Color', hybColor, 'MarkerFaceColor', hybColor, 'MarkerEdgeColor', bgColor);


ax.Color          = bgColor;
ax.XColor         = [0.15 0.15 0.15];
ax.YColor         = [0.15 0.15 0.15];
ax.GridColor      = [0.75 0.75 0.75];
ax.GridAlpha      = 0.6;
ax.GridLineStyle  = '-';
ax.FontSize       = 12;
ax.FontName       = 'Helvetica';
ax.LineWidth      = 0.8;
ax.Box            = 'off';
ax.TickDir        = 'out';

grid(ax, 'on');

% X-axis ticks
ax.XTick = loadList;
xlim(ax, [min(loadList) max(loadList)]);

% Y-axis range with headroom
yMax = max([T_RF, T_VLC, T_HY]) * 1.18;
yMin = max(0, min([T_RF, T_VLC, T_HY]) * 0.80);
ylim(ax, [yMin yMax]);

% Y-axis "k" suffix
ytickformat(ax, '%g k');

%% STEP 8: Labels
xlabel(ax, 'Offered load  (packets / user / step)', ...
    'FontSize', 13, 'Color', [0.15 0.15 0.15]);
ylabel(ax, 'Throughput  (kbps)', ...
    'FontSize', 13, 'Color', [0.15 0.15 0.15]);


lg = legend(ax, 'RF only', 'VLC only', 'Hybrid', ...
    'Location', 'northwest', ...
    'FontSize', 12, ...
    'TextColor', [0.15 0.15 0.15], ...
    'EdgeColor', [0.80 0.80 0.80]);
lg.Color = bgColor;