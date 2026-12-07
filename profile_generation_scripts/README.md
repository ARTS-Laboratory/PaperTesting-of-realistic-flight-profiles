# Aircraft altitude-to-power model

`aircraft_altitude_to_power.slx` converts an altitude-vs-time mission into a
battery power profile. The airborne path uses a parabolic drag polar and
climb/descent potential-energy rate. A separate ground path accounts for
taxi rolling resistance, low-speed drag, and hotel loads at zero altitude.

## Run

1. Open this folder in MATLAB.
2. Edit `setup_aircraft_power_profile.m` for aircraft, weather, efficiencies,
   ground loads, speed assumptions, and altitude waypoints.
3. Run `run_aircraft_power_profile.m`.

## Pack and cell profiles

Edit the battery section in `setup_aircraft_power_profile.m` to set the cell
specifications, series and parallel counts, and non-cell pack mass. The
illustrative 222S50P pack is 799.2 V nominal. It has 615 kg total pack mass
and 133.9 kWh nominal energy using the minimum standard discharge capacity.
The 1,085 kg non-pack mass assumption preserves the previous 1,700 kg gross
mass at these defaults. Changing cell mass or count changes gross mass
used in the airborne and taxi calculations.

The [Samsung SDI 35E specification](https://www.dnd.hu/uploads/termek_doc/samsung_35e_data_sheet.pdf)
gives a nominal 3.60 V, minimum 3.35 Ah standard discharge capacity, maximum
50 g mass and 8 A continuous discharge current. The pack arrangement and
non-cell mass are model assumptions.

The model logs pack power (W) and current (A) in the simulation output.
The Simulink `Single_Cell_Profiles` subsystem divides pack power by total
cell count and pack current by parallel count. The `Save_Cell_Profiles`
block writes `single_cell_simulink.mat`, containing the `cell_profiles`
timeseries with columns [cell power W, cell current A]. The run script reads
it, plots both channels, and includes them in `example_power_profile.csv`,
`example_power_profile_results.mat`, and `example_power_profile.png`.
Positive current means discharge.
The scaling assumes nominal voltage and equal cell sharing. Voltage sag,
temperature, state of charge and cell imbalance are outside this model.

## Southeastern comparison

The run script uses the configured Profile 1 reference CSVs for Greenville
to Augusta, Charlotte to Myrtle Beach, and Augusta to Myrtle Beach. The
reference curves are fuel-derived power estimates on their original elapsed
time axes. The simulated curve is electric battery demand for the configured
mission. The overlay and full-window summary are saved as
`southeastern_comparison.png` and `southeastern_comparison.csv`.

The shared reference CSVs contain time and power. For an altitude overlay,
set column 3 of `reference.flights` to a matching CSV relative to
`reference.root`. Use a header followed by two columns, `Time_s,Altitude_m`,
with the same elapsed time origin as the reference power and altitude
relative to the ground. Update `reference.root` if the reference folder moves.

Altitude alone does not uniquely define power because forward airspeed,
wind, aircraft mass, and aerodynamic coefficients are also required. The
setup script therefore keeps those assumptions explicit and editable.

The included values are conceptual Cessna-206-class assumptions, not
certified manufacturer data and not a validated BETA aircraft model.
