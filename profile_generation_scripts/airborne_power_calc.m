function power_W = airborne_power_calc(u, aircraft, environment, efficiency, flight)
%AIRBORNE_POWER_CALC Battery power required while airborne.
% u = [altitude_m; vertical_speed_mps; true_airspeed_mps]

altitude_m = max(u(1), 0);
vertical_speed_mps = u(2);
tas_mps = max(u(3) + environment.headwind_mps, 1);

rho = environment.rho0_kgpm3 * ...
    exp(-altitude_m / environment.density_scale_height_m);
weight_N = aircraft.mass_kg * environment.gravity_mps2;
dynamic_pressure_Pa = 0.5 * rho * tas_mps^2;
CL = weight_N / max(dynamic_pressure_Pa * aircraft.wing_area_m2, 1);
induced_factor = 1 / (pi * aircraft.aspect_ratio * aircraft.oswald_efficiency);
CD = aircraft.CD0 + induced_factor * CL^2;
drag_N = dynamic_pressure_Pa * aircraft.wing_area_m2 * CD;

mechanical_power_W = drag_N * tas_mps + weight_N * vertical_speed_mps;
chain_efficiency = efficiency.propulsive * efficiency.motor * efficiency.inverter;

if mechanical_power_W >= 0
    propulsion_battery_power_W = mechanical_power_W / chain_efficiency;
elseif efficiency.regen_enabled
    propulsion_battery_power_W = mechanical_power_W * efficiency.regen_fraction;
else
    propulsion_battery_power_W = 0;
end

power_W = propulsion_battery_power_W + flight.airborne_aux_power_W;
power_W = min(power_W, aircraft.max_battery_power_W);
end

