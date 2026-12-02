data = readtable("data/PM25.csv");

PM25_concentration = data.PM25;

hours = data.Time;
start_date = datetime(2013,3,1);
dates = start_date + hours/24;
valid = ~isnan(PM25_concentration);

dates_valid = dates(valid); 
concentration_valid = PM25_concentration(valid); 
 
plot(dates_valid, concentration_valid, "b", "LineWidth", 1); %we plot the real values 
hold on
N = length(concentration_valid); 
n_train = floor(0.95 * N); % number of values use to train our program

train_data = concentration_valid(1:n_train);

test_data = concentration_valid(n_train + 1 : end);

Model1 = arima(14,0,14);
estimate_Model1 = estimate(Model1, train_data);
 
num_periods = 150;



Concentration_forecast = forecast( estimate_Model1, num_periods, train_data)
forecastHours = dates_valid(sn_train + 1:n_train + num_periods);
plot(forecastHours, Concentration_forecast, "r--", "LineWidth", 1.5);
legend("Observed", "Forecast");
xtickformat("dd/MM/yyyy");
xlim([datetime(2013,3,1), datetime(2017,2,28)]);
xtickangle(45);
xlabel("Time");
ylabel("PM2.5 concentration (µg/m³)");
saveas(gcf, "visualisation/forecast.png");
grid on
hold off



figure;
boxplot(data.PM25,data.Month, "Symbol","");
xlabel("Month");
ylabel("PM 2.5 Concentration (μg/m3)");
title('Air Quality by Month');
xticks(1:12);
xticklabels({'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', ...
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'});
grid on