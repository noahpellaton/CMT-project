data = readtable("data/PM25.csv");

PM25_concentration = data.PM25;

hours = data.Time;

valid = ~isnan(PM25_concentration);

hours_valid = hours(valid);
concentration_valid = PM25_concentration(valid);

plot(hours_valid, concentration_valid, "b", "LineWidth", 1);