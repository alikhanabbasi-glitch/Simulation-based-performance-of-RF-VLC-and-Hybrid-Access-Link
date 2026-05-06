 clc; clear; close all;

%% ===============================

RF  = [153.0, 76.12, 23.88];
VLC = [84.64, 42.11, 57.89];
HY  = [161.83, 80.51, 19.49];

data = [RF; VLC; HY];

metrics = {'Throughput (kbps)','PDR (%)','PLR (%)'};
labels  = {'RF Only','VLC Only','Hybrid'};

%% ===============================
% PLOT
%% ===============================

figure('Color','w');
b = bar(data','grouped'); hold on;

%% Colors 
b(1).FaceColor = [0 0.447 0.741];     % blue
b(2).FaceColor = [0.85 0.65 0.13];    % golden 
b(3).FaceColor = [0.2 0.7 0.5];       % green

%% Axis
set(gca,'XTickLabel',metrics,...
    'FontName','Times New Roman',...
    'FontSize',12);

ylabel('Metric Value','FontName','Times New Roman');

title('Performance Comparison: RF-Only vs. VLC-Only vs. Hybrid',...
    'FontName','Times New Roman','FontWeight','bold');

legend(labels,'Location','northeast');

ylim([0 180]);

for i = 1:3
    x = b(i).XEndPoints;
    y = b(i).YEndPoints;

    for j = 1:length(x)
        text(x(j), y(j)+3, sprintf('%.2f', data(i,j)),...
            'HorizontalAlignment','center',...
            'FontWeight','bold',...
            'FontSize',11,...
            'Color', b(i).FaceColor);
    end
end

grid off;
box on;