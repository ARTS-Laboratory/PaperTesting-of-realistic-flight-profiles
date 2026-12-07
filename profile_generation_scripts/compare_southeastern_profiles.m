function compare_southeastern_profiles(result, reference, output_folder)
% Overlay the simulated mission and reference series in their native time windows.
files = fullfile(reference.root, string(reference.flights(:,2)));
available = isfile(files);
if any(~available)
    warning('Missing Southeastern reference files: %s', strjoin(files(~available), ', '));
end
if ~any(available)
    return
end

comparison = figure('Name','Southeastern Flight Profile Comparison', ...
    'Position',[100 100 1050 690], 'Color','white');
tiledlayout(comparison,2,1);
altitude_axes = nexttile;
plot(altitude_axes,result.Time_s/60,result.Altitude_m,'k','LineWidth',1.8, ...
    'DisplayName','Simulated mission');
hold(altitude_axes,'on');
title(altitude_axes,'Altitude');
ylabel(altitude_axes,'Altitude (m)');
grid(altitude_axes,'on');
power_axes = nexttile;
plot(power_axes,result.Time_s/60,result.Battery_Power_W/1000,'k','LineWidth',1.8, ...
    'DisplayName','Simulated battery demand');
hold(power_axes,'on');
title(power_axes,'Simulated battery demand and fuel-derived reference power');
xlabel(power_axes,'Elapsed time (min)');
ylabel(power_axes,'Power (kW)');
grid(power_axes,'on');

labels = ["Simulated battery demand"; string(reference.flights(available,1))];
peak_kW = zeros(size(labels));
energy_kWh = zeros(size(labels));
duration_min = zeros(size(labels));
peak_kW(1) = max(result.Battery_Power_W)/1000;
energy_kWh(1) = trapz(result.Time_s,result.Battery_Power_W)/3.6e6;
duration_min(1) = (result.Time_s(end)-result.Time_s(1))/60;
altitude_available = false(size(labels));
altitude_available(1) = true;
colors = lines(nnz(available));
indices = find(available);
for row = 1:numel(indices)
    index = indices(row);
    ref = readmatrix(files(index), 'NumHeaderLines', 1);
    validate_series(ref, files(index));
    plot(power_axes,ref(:,1),ref(:,2),'Color',colors(row,:), ...
        'LineWidth',1.3,'DisplayName',labels(row+1));
    peak_kW(row+1) = max(ref(:,2));
    energy_kWh(row+1) = trapz(ref(:,1),ref(:,2))/60;
    duration_min(row+1) = ref(end,1)-ref(1,1);

    if ~isempty(reference.flights{index,3})
        altitude_path = fullfile(reference.root, reference.flights{index,3});
        altitude = readmatrix(altitude_path,'NumHeaderLines',1);
        validate_series(altitude, altitude_path);
        plot(altitude_axes,altitude(:,1)/60,altitude(:,2),'Color',colors(row,:), ...
            'LineWidth',1.3,'DisplayName',labels(row+1));
        altitude_available(row+1) = true;
    end
end
if ~all(altitude_available)
    subtitle(altitude_axes,'Reference altitude shown only when a matching trace is supplied');
end
legend(altitude_axes,'Location','best');
legend(power_axes,'Location','best');
linkaxes([altitude_axes,power_axes],'x');
summary = table(labels,duration_min,peak_kW,energy_kWh,altitude_available, ...
    'VariableNames',{'Profile','Sampled_Duration_min','Peak_Power_kW', ...
    'Profile_Energy_kWh','Altitude_Available'});
if reference.save ==1
    writetable(summary,fullfile(output_folder,'southeastern_comparison.csv'));
    exportgraphics(comparison,fullfile(output_folder,'southeastern_comparison.png'),'Resolution',150);
end
end

function validate_series(series, path)
assert(size(series,1)>=2 && size(series,2)==2 && all(isfinite(series),'all') && ...
    all(diff(series(:,1))>0), 'Expected two finite columns and increasing time in %s.', path);
end
