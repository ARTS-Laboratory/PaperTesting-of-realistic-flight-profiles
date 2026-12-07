function power_W = ground_power_calc(u, aircraft, environment, efficiency, ground)
%GROUND_POWER_CALC Taxi traction plus hotel power.
% u = [ground_mode; ground_speed_mps]

ground_mode = u(1) >= 0.5;
speed_mps = max(u(2), 0);
rolling_force_N = ground.rolling_resistance_coeff * aircraft.mass_kg * ...
    environment.gravity_mps2;
aero_force_N = 0.5 * environment.rho0_kgpm3 * ...
    ground.equivalent_drag_area_m2 * speed_mps^2;
traction_power_W = (rolling_force_N + aero_force_N) * speed_mps / ...
    (ground.tire_drivetrain_efficiency * efficiency.motor * efficiency.inverter);
power_W = double(ground_mode) * (ground.hotel_power_W + traction_power_W);
end

