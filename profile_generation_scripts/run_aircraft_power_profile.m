%% Run and plot the altitude-to-power conversion
setup_aircraft_power_profile;
save =0; % set as a 0 if you want to save the csvs and figures
model_name = 'aircraft_altitude_to_power';
load_system(model_name);
output_folder = fileparts(mfilename('fullpath'));
cell_log_path = fullfile(output_folder, 'single_cell_simulink.mat');
sim_input = Simulink.SimulationInput(model_name);
sim_input = setBlockParameter(sim_input, [model_name '/Save_Cell_Profiles'], ...
    'Filename', cell_log_path);
sim_out = sim(sim_input);

power_profile = sim_out.power_profile;
current_profile = sim_out.current_profile;
cell_log = load(cell_log_path, 'cell_profiles');
cell_profiles = cell_log.cell_profiles; % Columns: watts, amps. Positive = discharge.
assert(isequal(cell_profiles.Time, power_profile.Time, current_profile.Time), ...
    'Pack and cell logs do not share a time grid.');
cell_power_W = cell_profiles.Data(:,1);
cell_current_A = cell_profiles.Data(:,2);

mission_figure = figure('Name', 'Aircraft Mission Power Profile', ...
    'Position', [100 40 1050 950], 'Color', 'white');
tiledlayout(mission_figure, 5, 1, 'TileSpacing', 'compact');
altitude_axes = nexttile;
plot(mission.time_s, mission.altitude_m, 'LineWidth', 1.4);
ylabel('Altitude (m)'); grid on;
power_axes = nexttile;
plot(power_profile.Time, power_profile.Data/1000, 'LineWidth', 1.4);
ylabel('Battery power (kW)'); grid on;
pack_current_axes = nexttile;
plot(current_profile.Time, current_profile.Data, 'LineWidth', 1.4);
ylabel('Pack current (A)'); grid on;
cell_power_axes = nexttile;
plot(cell_profiles.Time, cell_power_W, 'LineWidth', 1.4);
ylabel('Cell power (W)'); grid on;
cell_current_axes = nexttile;
plot(cell_profiles.Time, cell_current_A, 'LineWidth', 1.4);
yline(battery.cell_continuous_discharge_A, '--', '35E continuous rating');
ylabel('Cell current (A)'); xlabel('Time (s)'); grid on;
linkaxes([altitude_axes, power_axes, pack_current_axes, cell_power_axes, cell_current_axes], 'x');

fprintf('Peak battery power: %.1f kW\n', max(power_profile.Data)/1000);
mission_energy_kWh = trapz(power_profile.Time, power_profile.Data)/3.6e6;
fprintf('Mission energy: %.1f kWh\n', mission_energy_kWh);
fprintf('Pack: %dS%dP, %.1f V, %.1f nominal kWh, %.1f kg. Aircraft: %.1f kg.\n', ...
    battery.series_cells, battery.parallel_cells, battery.nominal_voltage_V, ...
    battery.nominal_energy_kWh, battery.pack_mass_kg, aircraft.mass_kg);
fprintf('Peak cell load: %.2f W / %.2f A (positive is discharge).\n', ...
    max(cell_power_W), max(cell_current_A));
if max(cell_current_A) > battery.cell_continuous_discharge_A
    warning('Peak estimated cell current exceeds the configured continuous rating.');
end
if mission_energy_kWh > battery.nominal_energy_kWh
    warning('Net mission energy exceeds the pack nominal energy estimate.');
end

result_table = table(power_profile.Time, ...
    interp1(mission.time_s, mission.altitude_m, power_profile.Time), ...
    power_profile.Data, current_profile.Data, cell_power_W, cell_current_A, ...
    'VariableNames', {'Time_s','Altitude_m','Battery_Power_W','Battery_Current_A', ...
    'Cell_Power_W','Cell_Current_A'});
if save ==1
    writetable(result_table, fullfile(output_folder, 'example_power_profile.csv'));
    exportgraphics(mission_figure, fullfile(output_folder, 'example_power_profile.png'), ...
        'Resolution', 150);
    save(fullfile(output_folder, 'example_power_profile_results.mat'), ...
    'result_table', 'power_profile', 'current_profile', 'cell_profiles', 'aircraft', ...
    'environment', 'efficiency', 'flight', 'ground', 'battery', 'mission');
end
compare_southeastern_profiles(result_table, reference, output_folder);
