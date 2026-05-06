function d = distance_calc(pos1, pos2)

d = sqrt(sum((pos1 - pos2).^2));

end