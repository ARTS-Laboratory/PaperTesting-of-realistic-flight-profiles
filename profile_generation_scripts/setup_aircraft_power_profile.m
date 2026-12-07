%% Editable inputs for altitude-to-power model
% Run this script before simulating aircraft_altitude_to_power.slx.
% All values are SI units unless noted otherwise.

%% Aircraft: conceptual Cessna-206-class electric conversion
aircraft.mass_without_pack_kg = 1085; % Airframe, payload and other equipment
aircraft.wing_area_m2 = 16.2;
aircraft.aspect_ratio = 7.5;
aircraft.oswald_efficiency = 0.80;
aircraft.CD0 = 0.035;
aircraft.max_battery_power_W = 250e3;

%% Propulsion and electrical efficiencies
efficiency.propulsive = 0.82;
efficiency.motor = 0.95;
efficiency.inverter = 0.97;
efficiency.regen_enabled = false;
efficiency.regen_fraction = 0.20;

%% Atmosphere and weather
environment.rho0_kgpm3 = 1.225;
environment.density_scale_height_m = 8500;
environment.gravity_mps2 = 9.80665;
environment.headwind_mps = 0;
environment.temperature_offset_C = 0;

%% On-ground electrical demand
ground.rolling_resistance_coeff = 0.025;
ground.tire_drivetrain_efficiency = 0.85;
ground.equivalent_drag_area_m2 = 1.8;
ground.hotel_power_W = 3000;
ground.taxi_speed_mps = 5;
ground.altitude_threshold_m = 2;

%% Airborne auxiliary demand and speed schedule
flight.airborne_aux_power_W = 4000;
flight.climb_tas_mps = 60;
flight.cruise_tas_mps = 72;
flight.descent_tas_mps = 65;
flight.roc_deadband_mps = 0.15;

%% Battery pack: Samsung SDI INR18650-35E, illustrative topology
battery.cell_model = 'Samsung SDI INR18650-35E';
battery.cell_nominal_voltage_V = 3.60;
battery.cell_capacity_Ah = 3.35; % Datasheet minimum standard discharge capacity
battery.cell_mass_kg = 0.050; % Datasheet upper bound
battery.cell_continuous_discharge_A = 8;
battery.series_cells = 222;
battery.parallel_cells = 50;
battery.non_cell_mass_kg = 60; % Enclosure, cooling, busbars and electronics

%Validating that the previously defined variables are entered correctly
%Will produce an error if something is awry
validateattributes(battery.series_cells, {'numeric'}, {'scalar','integer','positive','finite'});
validateattributes(battery.parallel_cells, {'numeric'}, {'scalar','integer','positive','finite'});
validateattributes(battery.cell_mass_kg, {'numeric'}, {'scalar','positive','finite'});
validateattributes(battery.cell_nominal_voltage_V, {'numeric'}, {'scalar','positive','finite'});
validateattributes(battery.cell_capacity_Ah, {'numeric'}, {'scalar','positive','finite'});
validateattributes(battery.non_cell_mass_kg, {'numeric'}, {'scalar','nonnegative','finite'});

% Derived battery and aircraft properties
battery.cell_count = battery.series_cells * battery.parallel_cells; % Total number of cells in the battery pack
battery.nominal_voltage_V = battery.series_cells * battery.cell_nominal_voltage_V; % Volatge of the battery pack
battery.nominal_energy_kWh = battery.nominal_voltage_V * ... % energy capcity of the pack in kWh
    battery.parallel_cells * battery.cell_capacity_Ah / 1000;
battery.pack_mass_kg = battery.cell_count * battery.cell_mass_kg + battery.non_cell_mass_kg;  % Battery mass including cell and packaging
aircraft.mass_kg = aircraft.mass_without_pack_kg + battery.pack_mass_kg;  % Total aircraft mass

%% Southeastern reference comparison (used by the run script)
reference.root = 'C:/Users/oadebajo/OneDrive/Documents/Research/USC research/Flight load profiles';
% Time in minutes and reference power in kW. Each row selects one flight.
reference.flights = {
    'Greenville to Augusta', 'Greenville to Augusta/Profile2/fuel_flow/interp_extracted_points_power1_shaft.csv', '';
    'Charlotte to Myrtle Beach', 'Charlotte to Myrtle Beach/Profile9/fuel_flow/interp_extracted_points_power1_shaft.csv', '';
    'Augusta to Charleston', 'Augusta to Charleston/Profile1/interp_extracted_points_power1_shaft.csv', ''
};
reference.save =0; % set as 1 to save comparison based files in compare_southeastern_profiles.m file
% Optional third column: matching altitude CSV with Time_s,Altitude_m.
% Use the same elapsed-time origin as the power file and ground-relative altitude.

%% Altitude profile [time_s, altitude_m]
taxi=18*60; % IN SECONDS; USE TO ADJUST START TIME OF TAKEOFF
% Replace these two columns with a profile from a file if desired.
mission_data = [ ...
       0,    0; ...
     120+taxi,    0; ...
     720+taxi, 2500; ...
    1800+taxi, 2500; ...
    2400+taxi,    0; ...
    2520+taxi,    0];

% Resample to a fixed grid. Linear altitude interpolation produces a
% physically meaningful constant climb/descent rate between waypoints.
mission.sample_time_s = 1;
mission.time_s = (mission_data(1,1):mission.sample_time_s:mission_data(end,1))';
mission.altitude_m = interp1(mission_data(:,1), mission_data(:,2), ...
    mission.time_s, 'linear');

% Vertical speed comes only from the supplied altitude profile.
mission.vertical_speed_mps = gradient(mission.altitude_m, mission.sample_time_s);

% Ground mode remains active at zero altitude before takeoff and after
% landing, which keeps taxi and hotel loads separate from aerodynamics.
mission.ground_mode = double(mission.altitude_m <= ground.altitude_threshold_m);
mission.ground_speed_mps = ground.taxi_speed_mps .* mission.ground_mode;

% Assumed TAS is editable because altitude alone cannot uniquely determine
% forward speed. The schedule is chosen using climb rate.
mission.true_airspeed_mps = flight.cruise_tas_mps .* ones(size(mission.time_s));
mission.true_airspeed_mps(mission.vertical_speed_mps > flight.roc_deadband_mps) = ...
    flight.climb_tas_mps;
mission.true_airspeed_mps(mission.vertical_speed_mps < -flight.roc_deadband_mps) = ...
    flight.descent_tas_mps;
mission.true_airspeed_mps(logical(mission.ground_mode)) = 0;

altitude_profile = timeseries(mission.altitude_m, mission.time_s);
vertical_speed_profile = timeseries(mission.vertical_speed_mps, mission.time_s);
true_airspeed_profile = timeseries(mission.true_airspeed_mps, mission.time_s);
ground_mode_profile = timeseries(mission.ground_mode, mission.time_s);
ground_speed_profile = timeseries(mission.ground_speed_mps, mission.time_s);
mission_stop_time = mission.time_s(end);

disp('Aircraft power-profile inputs loaded.');

