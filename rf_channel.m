function [snr_dB] = rf_channel(distance, params)

lambda = params.c / params.frequency;

% Friis equation (received power)
Pr = params.txPower * params.txGain * params.rxGain * ...
     (lambda / (4*pi*distance))^2;

% Convert to dB
Pr_dB = 10*log10(Pr);

% Noise power
N = params.k * params.temperature * params.bandwidth;
N_dB = 10*log10(N);

% SNR in dB
snr_dB = Pr_dB - N_dB;

% ------------------------------
% ADD RANDOM FADING (VERY IMPORTANT)
% ------------------------------
fading = randn * 5;   % Gaussian noise (±5 dB variation)

snr_dB = snr_dB + fading;

end