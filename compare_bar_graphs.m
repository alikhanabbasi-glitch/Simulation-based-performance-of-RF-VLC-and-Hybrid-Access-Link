 clear; clc; close all;

 
params = config3();

RF  = simulate_network(params,1);
VLC = simulate_network(params,2);
HY  = simulate_network(params,3);

labels = {'RF Only','VLC Only','Hybrid'};

set(groot,'defaultAxesFontName','Times New Roman');
set(groot,'defaultAxesFontSize',13);
set(groot,'defaultAxesFontWeight','bold');

 

plot_bar(labels,[RF.throughput VLC.throughput HY.throughput],...
'Throughput (bps)','Throughput Comparison',[100 100 460 350]);

plot_bar(labels,[RF.avgDelay VLC.avgDelay HY.avgDelay]*1000,...
'Average Delay (ms)','Delay Comparison',[120 120 460 350]);

plot_bar(labels,[RF.PDR VLC.PDR HY.PDR]*100,...
'PDR (%)','PDR Comparison',[140 140 460 350]);

plot_bar(labels,[RF.PLR VLC.PLR HY.PLR]*100,...
'PLR (%)','PLR Comparison',[160 160 460 350]);

plot_bar(labels,[RF.availability VLC.availability HY.availability]*100,...
'Availability (%)','Availability Comparison',[180 180 460 350]);

 
function plot_bar(labels,vals,ylab,ttl,pos)

figure('Color','w','Position',pos);

x = [1 1.6 2.2];    

b = bar(x,vals,0.18);    
b.FaceColor = [0.45 0.72 0.95];   
b.EdgeColor = 'none';

ax = gca;
ax.XTick = x;
ax.XTickLabel = labels;
ax.YGrid = 'on';
ax.GridAlpha = 0.14;
ax.Box = 'on';
ax.LineWidth = 1.0;

xlim([0.6 2.6]);
ylim([0 max(vals)*1.18]);

ylabel(ylab,'FontSize',13);
title(ttl,'FontSize',14,'FontWeight','bold');

end