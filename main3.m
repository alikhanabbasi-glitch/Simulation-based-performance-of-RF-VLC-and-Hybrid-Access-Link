% ===============================
% main3.m
% Single Run Hybrid Simulation
% ===============================

clear; clc; close all;

rng(1);                 % repeatable result

params = config3();     % load parameters

%% Run Modes
RF  = simulate_network(params,1);
VLC = simulate_network(params,2);
HY  = simulate_network(params,3);
%% Print Results
fprintf('\n=====================================\n');
fprintf('      FINAL COMPARISON RESULTS\n');
fprintf('=====================================\n');

fprintf('\n----------- RF ONLY -----------\n');
fprintf('Throughput   : %.2f bps\n',RF.throughput);
fprintf('Delay        : %.4f ms\n',RF.propDelay*1000);
fprintf('PDR          : %.4f\n',RF.PDR);
fprintf('PLR          : %.4f\n',RF.PLR);
fprintf('Availability : %.4f\n',RF.availability);

fprintf('\n----------- VLC ONLY ----------\n');
fprintf('Throughput   : %.2f bps\n',VLC.throughput);
fprintf('Delay        : %.4f ms\n',VLC.propDelay*1000);
fprintf('PDR          : %.4f\n',VLC.PDR);
fprintf('PLR          : %.4f\n',VLC.PLR);
fprintf('Availability : %.4f\n',VLC.availability);

fprintf('\n----------- HYBRID -----------\n');
fprintf('Throughput   : %.2f bps\n',HY.throughput);
fprintf('Delay        : %.4f ms\n',HY.propDelay*1000);
fprintf('PDR          : %.4f\n',HY.PDR);
fprintf('PLR          : %.4f\n',HY.PLR);
fprintf('Availability : %.4f\n',HY.availability);

%% ===============================
% Figure 1 : Throughput Comparison
%% ===============================
figure('Color','w');

bar([RF.throughput VLC.throughput HY.throughput]);

set(gca,'XTickLabel',{'RF','VLC','Hybrid'});
ylabel('Throughput (bps)');
title('Throughput Comparison');
grid on;

%% ===============================
% Figure 2 : Delay Comparison
%% ===============================
figure('Color','w');

bar([RF.propDelay VLC.propDelay HY.propDelay]*1000);

set(gca,'XTickLabel',{'RF','VLC','Hybrid'});
ylabel('Propagation Delay (ms)');
title('Delay Comparison');
grid on;

%% ===============================
% Figure 3 : PDR Comparison
%% ===============================
figure('Color','w');

bar([RF.PDR VLC.PDR HY.PDR]);

set(gca,'XTickLabel',{'RF','VLC','Hybrid'});
ylabel('Packet Delivery Ratio');
title('PDR Comparison');
grid on;

%% ===============================
% Figure 4 : Availability Comparison
%% ===============================
figure('Color','w');

bar([RF.availability VLC.availability HY.availability]);

set(gca,'XTickLabel',{'RF','VLC','Hybrid'});
ylabel('Availability');
title('Link Availability Comparison');
grid on;