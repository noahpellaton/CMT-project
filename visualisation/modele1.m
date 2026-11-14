data = readtable("data/PM25.csv");

PM25_concentration = data.PM25;

hours = data.Time;

valid = ~isnan(PM25_concentration);

hours_valid = hours(valid);
concentration_valid = PM25_concentration(valid);
 
plot(hours_valid, concentration_valid, "b", "LineWidth", 1); %we plot the real values 
hold on
N = length(concentration_valid); 
n_train = floor(0.95 * N); % number of values use to train our program

train_data = concentration_valid(1:n_train);

test_data = concentration_valid(n_train + 1 : end);

Model1 = arima(14,0,14);
estimate_Model1 = estimate(Model1, train_data);
 
num_periods = 150;




% Test de stationnarité
[h,pValue] = adftest(train_data);

fprintf('Résultat du test : %d\n', h);
fprintf('P-value : %.4f\n', pValue);




Concentration_forecast = forecast( estimate_Model1, num_periods, train_data)
forecastHours = hours_valid(n_train + 1:n_train + num_periods);
plot(forecastHours, Concentration_forecast, "r--", "LineWidth", 1.5);
legend("Observed", "Forecast");
xlabel("Time");
ylabel("PM2.5 concentration");