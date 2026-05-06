function [snr_dB] = rf_channel(distance, params)

lambda = params.c / params.frequency;

% Friis equation
Pr = params.txPower * params.txGain * params.rxGain * ...
     (lambda / (4*pi*distance))^2;

% Noise
N = params.k * params.temperature * params.bandwidth;

% SNR
snr = Pr / N;
snr_dB = 10 * log10(snr);

end