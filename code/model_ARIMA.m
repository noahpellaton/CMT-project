%% implementation of arima
% This code calculates the parameters of ARIMA (c, e, phi and theta) based on the training set
% It applies the model to the test set, predicts 5 hours ahead each hour.
% It also computes the parameters used to compute the AQI for ARIMA using the function "code/define_AQI_values.m",
% and saves them in "results/AQI_parameters_ARIMA.csv".
% It plots the PM2.5 concentrations as a function of time, saved in "visualizations/PM2.5_ARIMA.pdf" 
% It calculates the maximal correlation and the best lag.
% A lag of 0 hours would mean that the model forecasts the concentration right on the spot. 
% The graphic is saved in "visualizations/correlation_ARIMA_model.pdf".


clear;
clc;
project_dir = fileparts(fileparts(mfilename("fullpath")));
load(fullfile(project_dir,"Variable_ARIMA.mat"));
load(fullfile(project_dir,"dates_separation.mat"));

%separate train and test data
train_concentration = concentration_valid(train_idx);
test_concentration = concentration_valid(test_idx);


n_test = length(test_concentration);
n_train = length(train_concentration);

%Computing the model
seasonal_period = 8760; % 12 months for hourly data (365*24)
Model1 = arima("ARLags", 1, "MALags", 1, ...
    "SARLags", seasonal_period, ...
    "SMALags", seasonal_period);
estimate_Model1 = estimate(Model1, train_concentration);

num_hours = 5; % predict 5 hours ahead
forecasted_concentration = NaN(n_test + num_hours,1);

for i = 1:n_test

    % Include training data and observed test data up to time i
    history = [train_concentration; test_concentration(1:i)];

    % Forecast 5 hours ahead
    y_forecast = forecast(estimate_Model1, num_hours, history);

    % Store the 5-hour-ahead forecast
    forecasted_concentration(i + num_hours) = y_forecast(end);

end

for i = 1 : n_test
    y_actual = test_concentration(i);

    % calculate one step ahead error
    y_one_step = c + phi*y_last_value + theta*e_last_value;
    e_new = y_actual - y_one_step;

    y_last_value = y_actual;
    e_last_value = e_new;

    %forecast 5 hours ahead
    y_temp = y_last_value;
    e_temp = e_last_value;

    for j = 1:num_hours 

        y_forecast = c + phi*y_temp + theta*e_temp;
        y_temp = y_forecast;
        e_temp = 0; %future error is unknown
    end
    % Calculate one-step-ahead prediction error

    forecasted_concentration(i+ num_hours) = y_forecast;
 
end


future_dates = dates_test(end) + duration(1:5,0,0)';
forecasted_dates = [dates_test;future_dates];

test_concentration = [test_concentration ; NaN(num_hours,1)];
save(fullfile(project_dir,"Variable_ARIMA.mat"), "estimate_Model1", "train_concentration", "-append" );

%Computing AQI values and create file
define_AQI_parameters(forecasted_concentration,test_concentration,forecasted_dates, "ARIMA");

% create file with forecasted value 

Forecast_table = table(forecasted_dates, test_concentration, forecasted_concentration, ...
    VariableNames = ["dates", "observed_PM25", "forecasted_PM25_5h"]);
writetable(Forecast_table, fullfile(project_dir, "results", "forecasted_PM25_ARIMA_5h.csv"));

%Plot
plot(forecasted_dates, test_concentration, "b", "LineWidth", 1);
hold on

plot(forecasted_dates, forecasted_concentration, "r--", "LineWidth", 1.5);
legend("Observed PM2.5", "Forecasted PM2.5")
xtickformat("dd/MM/yyyy");
xlim([train_end_date, datetime(2017,2,28)]);
xtickangle(45);
xlabel("Time");

ylabel("PM2.5 concentration (µg/m³)");
grid on
saveas(gcf, fullfile(project_dir, "visualizations", "PM2.5_ARIMA_model.pdf"));
hold off

%%Test
%compute correlation between test and forecasted concentration

max_lag = 15;

lags = -max_lag:max_lag;
correlations = NaN(size(lags));

for i = 1:length(lags)

    k = lags(i);

    if k > 0
        a = test_concentration(1:end-k);
        b = forecasted_concentration(1+k:end);

    elseif k < 0
        a = test_concentration(1-k:end);
        b = forecasted_concentration(1:end+k);

    else
        a = test_concentration;
        b = forecasted_concentration;
    end

    correlations(i) = corr(a(:),b(:),"Rows","complete");
end

[best_corr,idx] = max(correlations);

fprintf("best dephasag: %d hours\n",lags(idx));
fprintf("maximal correlation: %.3f\n",best_corr);


correlation_t0 = correlations(16)
figure;
plot(lags,correlations,"go-");
xlabel("lag (hours)");
ylabel("Correlation");
title("Temporal shift ARIMA");
grid on;
saveas(gcf, fullfile(project_dir,"visualizations", "correlation_ARIMA_model.pdf"));
   