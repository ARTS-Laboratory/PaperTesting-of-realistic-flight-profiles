function add_aircraft_cell_profiles(model)
% Add symmetric-cell scaling to the existing pack power and current paths.
load_system('simulink');
subsystem = [model '/Single_Cell_Profiles'];
if getSimulinkBlockHandle(subsystem) ~= -1
    return
end
add_block('built-in/Subsystem', subsystem, 'Position', [660 404 814 478]);
add_block('built-in/Inport', [subsystem '/Pack_Power_W'], ...
    'Port', '1', 'Position', [25 43 55 57]);
add_block('built-in/Inport', [subsystem '/Pack_Current_A'], ...
    'Port', '2', 'Position', [25 123 55 137]);
add_block('built-in/Gain', [subsystem '/Power_Per_Cell_W'], ...
    'Gain', '1/battery.cell_count', 'Position', [106 34 177 66]);
add_block('built-in/Gain', [subsystem '/Current_Per_Cell_A'], ...
    'Gain', '1/battery.parallel_cells', 'Position', [106 114 177 146]);
add_block('built-in/Outport', [subsystem '/Cell_Power_W'], ...
    'Port', '1', 'Position', [241 43 271 57]);
add_block('built-in/Outport', [subsystem '/Cell_Current_A'], ...
    'Port', '2', 'Position', [241 123 271 137]);
add_line(subsystem, 'Pack_Power_W/1', 'Power_Per_Cell_W/1');
add_line(subsystem, 'Pack_Current_A/1', 'Current_Per_Cell_A/1');
add_line(subsystem, 'Power_Per_Cell_W/1', 'Cell_Power_W/1');
add_line(subsystem, 'Current_Per_Cell_A/1', 'Cell_Current_A/1');

add_block('built-in/Mux', [model '/Cell_Power_And_Current'], ...
    'Inputs', '2', 'Position', [857 402 862 480]);
add_block('simulink/Sinks/To File', [model '/Save_Cell_Profiles'], ...
    'Filename', 'single_cell_simulink.mat', 'MatrixName', 'cell_profiles', ...
    'SaveFormat', 'Timeseries', 'Position', [912 421 1060 461]);
add_line(model, 'Flight_Ground_Selector/1', 'Single_Cell_Profiles/1', 'autorouting', 'on');
add_line(model, 'Battery_Current_Request/1', 'Single_Cell_Profiles/2', 'autorouting', 'on');
add_line(model, 'Single_Cell_Profiles/1', 'Cell_Power_And_Current/1', 'autorouting', 'on');
add_line(model, 'Single_Cell_Profiles/2', 'Cell_Power_And_Current/2', 'autorouting', 'on');
add_line(model, 'Cell_Power_And_Current/1', 'Save_Cell_Profiles/1');
end
