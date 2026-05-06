 
%  Modes:  1 = RF-only   2 = VLC-only   3 = Hybrid
 
% ============================================================
clear; clc; close all;

%% ── 1. Experiment parameters ─────────────────────────────────
params       = config3();
loadList     = 1:5;          
runs         = 30;          
alpha        = 0.05;         
modeIDs      = [1, 2, 3];
modeLabels   = {'RF Only','VLC Only','Hybrid'};
nModes       = numel(modeIDs);
nLoad        = numel(loadList);

%% ── 2. Pre-allocate result tensor ────────────────────────────
%   lossRaw(r, i, m) = loss (%) for run r, load i, mode m
lossRaw = zeros(runs, nLoad, nModes);

%% ── 3. Monte Carlo simulation ────────────────────────────────
fprintf('Starting: %d modes × %d loads × %d replicates\n', ...
        nModes, nLoad, runs);

for i = 1:nLoad
    params.packetRate = loadList(i);

    for m = 1:nModes
        parfor r = 1:runs             
            rng(r, 'twister');         
            res = simulate_network(params, modeIDs(m));
            lossRaw(r, i, m) = res.overflowLoss * 100;
        end
    end
    fprintf('  Load %d / %d complete.\n', i, nLoad);
end

%% ── 4. Summary statistics ────────────────────────────────────
mu   = squeeze(mean(lossRaw, 1));          
sd   = squeeze(std(lossRaw,  0, 1));
sem  = sd / sqrt(runs);
tCrit = tinv(1 - alpha/2, runs - 1);       
ci   = tCrit * sem;                        
%% ── 5. Print results table ───────────────────────────────────
fprintf('\n%-6s  %-15s  %-15s  %-15s\n', ...
        'Load','RF (mean±CI)','VLC (mean±CI)','Hybrid (mean±CI)');
fprintf('%s\n', repmat('-', 1, 56));
for i = 1:nLoad
    fprintf('%-6d  %5.2f ± %-6.2f  %5.2f ± %-6.2f  %5.2f ± %-6.2f\n', ...
        loadList(i), ...
        mu(i,1), ci(i,1), ...
        mu(i,2), ci(i,2), ...
        mu(i,3), ci(i,3));
end


colors  = [0.0039  0.4510  0.6980;   % blue   – RF
           0.8353  0.3686  0.0000;   % orange – VLC
           0.1725  0.6275  0.1725];  % green  – Hybrid

markers  = {'o', 's', '^'};
lstyles  = {'-', '--', ':'};


fig = figure('Color', 'w', ...
             'Units', 'centimeters', ...
             'Position', [2 2 8.5 6.5]);

ax = axes('Parent',        fig, ...
          'FontName',      'Times New Roman', ...
          'FontSize',      8, ...
          'LineWidth',     0.75, ...
          'Box',           'on', ...
          'XGrid',         'on', ...
          'YGrid',         'on', ...
          'GridLineStyle', ':', ...
          'GridAlpha',     0.40);
hold(ax, 'on');

hLines = gobjects(nModes, 1);

for m = 1:nModes
    col = colors(m, :);

    
    xFill = [loadList,        fliplr(loadList)       ];
    yFill = [mu(:,m)'+ci(:,m)', fliplr(mu(:,m)'-ci(:,m)')];
    fill(ax, xFill, yFill, col, ...
         'FaceAlpha', 0.13, ...
         'EdgeColor', 'none', ...
         'HandleVisibility', 'off');     

    % — Mean curve ─────────────────────────────────────────
    hLines(m) = plot(ax, loadList, mu(:, m), ...
                     [lstyles{m}, markers{m}], ...
                     'Color',           col, ...
                     'LineWidth',       1.25, ...
                     'MarkerSize',      5, ...
                     'MarkerFaceColor', col, ...
                     'DisplayName',     modeLabels{m});
end

%% ── 7. Axes decoration ───────────────────────────────────────
xlabel(ax, 'Offered load (packets \cdot user^{-1} \cdot step^{-1})', ...
       'FontName', 'Times New Roman', 'FontSize', 8);
ylabel(ax, 'Overflow loss (%)', ...
       'FontName', 'Times New Roman', 'FontSize', 8);
title(ax, 'Overflow Loss vs. Offered Load', ...
       'FontName', 'Times New Roman', 'FontSize', 9, ...
       'FontWeight', 'bold');

legend(ax, hLines, ...
       'Location',  'northwest', ...
       'FontName',  'Times New Roman', ...
       'FontSize',  7, ...
       'Box',       'off');

xlim(ax, [loadList(1) - 0.2,  loadList(end) + 0.2]);
ylim(ax, [0, max(mu(:) + ci(:)) * 1.15]);
xticks(ax, loadList);

%% ── 8. Export ────────────────────────────────────────────────
exportgraphics(fig, 'overflow_vs_load.pdf', ...
               'ContentType', 'vector', ...
               'Resolution',  600);
exportgraphics(fig, 'overflow_vs_load.png', ...
               'Resolution', 600);
fprintf('\nFigures saved: overflow_vs_load.pdf / overflow_vs_load.png\n');