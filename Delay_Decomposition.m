 clc; clear; close all;

%% STEP 1: Setup
params = config3;
params.packetRate = 2;
runs = 20;
modes = {'RF Only', 'VLC Only', 'Hybrid'};

%% STEP 2: Initialize
prop  = zeros(3,1);
queue = zeros(3,1);

%% STEP 3: Simulation
for m = 1:3
    tempProp  = zeros(runs,1);
    tempQueue = zeros(runs,1);
    for r = 1:runs
        rng(r);
        out = simulate_network(params, m);
        tempProp(r)  = out.propDelay  * 1000;
        tempQueue(r) = out.queueDelay * 1000;
    end
    prop(m)  = mean(tempProp);
    queue(m) = mean(tempQueue);
end

%% STEP 4: Scale propagation for visibility (x50)
prop_vis = prop * 50;

%% STEP 5: Colors
bgColor    = [1.00 1.00 1.00];
propColor  = [0.22 0.49 0.72];
queueColor = [0.93 0.69 0.13];

%% STEP 6: Figure & axes
fig = figure('Color', bgColor, 'Position', [100 80 850 580]);
ax  = axes('Parent', fig);

%% STEP 7: Stacked bar
data = [prop_vis, queue];
b = bar(ax, data, 'stacked', 'BarWidth', 0.45);
b(1).FaceColor = propColor;  b(1).EdgeColor = 'none';
b(2).FaceColor = queueColor; b(2).EdgeColor = 'none';

hold(ax, 'on');

%% STEP 8: Value labels inside each segment
total = prop_vis + queue;
for m = 1:3
    % Propagation label inside blue segment
    if prop_vis(m) > max(total) * 0.03
        text(ax, m, prop_vis(m)/2, ...
            sprintf('%.2f ms', prop(m)), ...
            'HorizontalAlignment', 'center', ...
            'FontSize', 9, 'FontWeight', 'bold', ...
            'FontName', 'Times New Roman', ...
            'Color', [1 1 1]);
    end

    % Queueing label inside gold segment
    text(ax, m, prop_vis(m) + queue(m)/2, ...
        sprintf('%.2f ms', queue(m)), ...
        'HorizontalAlignment', 'center', ...
        'FontSize', 9.5, 'FontWeight', 'bold', ...
        'FontName', 'Times New Roman', ...
        'Color', [1 1 1]);

    % Total label on top
    text(ax, m, total(m) + max(total)*0.015, ...
        sprintf('%.2f ms', prop(m)+queue(m)), ...
        'HorizontalAlignment', 'center', ...
        'FontSize', 9.5, 'FontWeight', 'bold', ...
        'FontName', 'Times New Roman', ...
        'Color', [0.10 0.10 0.10]);
end

%% STEP 9: Axes styling
ax.Color         = bgColor;
ax.XColor        = [0.10 0.10 0.10];
ax.YColor        = [0.10 0.10 0.10];
ax.GridColor     = [0.75 0.75 0.75];
ax.GridAlpha     = 0.6;
ax.GridLineStyle = '-';
ax.FontSize      = 12;
ax.FontName      = 'Times New Roman';
ax.LineWidth     = 0.8;
ax.Box           = 'on';
ax.TickDir       = 'in';

grid(ax, 'on');
ax.XTick      = 1:3;
ax.XTickLabel = modes;
xlim(ax, [0.5 3.5]);
ylim(ax, [0, max(total) * 1.22]);
ytickformat(ax, '%.2f');

%% STEP 10: Labels, title & subtitle
ylabel(ax, 'Delay (ms)', ...
    'FontSize', 13, 'FontName', 'Times New Roman', 'Color', [0.10 0.10 0.10]);
xlabel(ax, 'Communication Mode', ...
    'FontSize', 13, 'FontName', 'Times New Roman', 'Color', [0.10 0.10 0.10]);
title(ax, 'Delay Decomposition Across Communication Modes', ...
    'FontSize', 14, 'FontWeight', 'bold', ...
    'FontName', 'Times New Roman', 'Color', [0.05 0.05 0.05]);
subtitle(ax, 'Averaged over all simulation runs', ...
    'FontSize', 9.5, 'FontName', 'Times New Roman', 'Color', [0.45 0.45 0.45]);

%% STEP 11: Legend
lg = legend(ax, 'Propagation Delay', 'Queueing Delay', ...
    'Location', 'northwest', ...
    'FontSize', 11, ...
    'FontName', 'Times New Roman', ...
    'TextColor', [0.10 0.10 0.10], ...
    'EdgeColor', [0.70 0.70 0.70]);
lg.Color = bgColor;