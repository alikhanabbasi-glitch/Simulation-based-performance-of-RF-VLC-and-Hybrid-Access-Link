function [vlc_ok] = vlc_channel(distance, params)

% Simple VLC model

% Convert distance to dB loss
Pr_dB = -20*log10(distance);

% Random blockage
if rand < params.blockageProb
    vlc_ok = 0;
    return;
end

% Check threshold
if Pr_dB > (params.vlcThreshold + 0.3*params.snrThreshold)
    vlc_ok = 1;
else
    vlc_ok = 0;
end

end