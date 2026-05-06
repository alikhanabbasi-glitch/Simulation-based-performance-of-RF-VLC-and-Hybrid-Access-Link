function satPos = orbit_model(params, t)

r = params.earthRadius + params.altitude;
omega = sqrt(params.mu / r^3);

satPos = zeros(params.numSatellites, 3);

for i = 1:params.numSatellites
    
    angle = omega*t + (2*pi/params.numSatellites)*(i-1);
    
    x = r * cos(angle);
    y = r * sin(angle);
    z = 0;
    
    satPos(i,:) = [x y z];
    
end

end