% random forest regression 
% It plots the PM2.5 concentrations as a function of time, and saves it in "visualizations/PM2.5_Random_Forest_model.pdf"
% computes the parameters used to compute the AQI for ARIMA using the function "code/define_AQI_values.m", and save them in "results/AQI_parameters_RFR.csv".
% calculates the maximal correlation and the best lag. The graphic is saved in "visualizations/correlation_RFR_model.pdf".
% evaluates the importance of each variables used by the regression model, and saves the histogram in "RFR_predictors_importance.pdf".
% computes the statistical metrics of the model and save them in "results/RFR_statistical_metrics.txt"


clear;
clc;
project_dir = fileparts(fileparts(mfilename("fullpath")));

load(fullfile(project_dir,"variable_forest_model.mat"));

% for the best results possible , we give the model many variable.
% At the end of this program, we plot a histogram with the importance
% each variable takes 
PM25_lag_1h = [NaN; PM25(1:end-1)];
PM25_lag_3h = [NaN(3,1); PM25(1:end-3)];
PM25_lag_6h = [NaN(6,1); PM25(1:end-6)];


PM10_lag_1h = [NaN; PM10(1:end-1)];
PM10_lag_3h = [NaN(3,1); PM10(1:end-3)];


PM10_change_3h = PM10 - PM10_lag_3h;
PM25_changes_3h = PM25 - PM25_lag_3h;
PM25_changes_1h = PM25 - PM25_lag_1h;

PM25_mean_3h = movmean(PM25, [2 0], "omitnan");

Table = table(dates, PM25, PM25_lag_1h, PM25_lag_3h, ...
    PM25_lag_6h, PM25_mean_3h, PM25_changes_1h, PM25_changes_3h, ...
    PM10, PM10_lag_1h, PM10_lag_3h, PM10_change_3h,...
    Temperature, Wind_speed, Rain, Pressure);

%Training our model


% should be the same as the  file "date_setting.m" but we use the RF values
train_end_date = datetime(2016,3,1,1,0,0);

% the target is the PM2.5 concentration in 5h
target = [PM25(6:end); NaN(5,1)]; 
future_dates = dates(end) + duration(1:5,0,0)';

target_dates = [dates(6:end); future_dates];

%valid_rows = all(isfinite(Table{:,2:end}),2) & isfinite(target);

train_idx = target_dates < train_end_date;
test_idx = target_dates >= train_end_date;

date_test = target_dates(test_idx);

X_train = Table(train_idx,2:end); %removing date from the training
X_test = Table(test_idx,2:end);

PM25_train = target(train_idx);
PM25_test = target(test_idx);

% training our regression model : using a bag method, with 200 learning
% cycle 
peak_threshold = prctile(PM25_train, 90); 
weights = ones(size(PM25_train)); 
weights(PM25_train >= peak_threshold) = 50; % giving more weight to peaks  


PM25_increase = PM25_train - PM25(train_idx);
increase_threshold = 20;
weights(PM25_increase >= increase_threshold) = 5;
Random_forest_model = fitrensemble(X_train, PM25_train,...
  "Weights",weights,...
  "Method", "bag", ...
  "NumLearningCycles", 200, ...
  "Learners",templateTree("MinLeafSize", 10)); 

forecasted_PM25_5h = predict(Random_forest_model,X_test);
%computing AQI value & creating files 


define_AQI_parameters(forecasted_PM25_5h, PM25_test, date_test,"RFR")

% create file with forecasted value 
Forecast_table = table(date_test, PM25_test, forecasted_PM25_5h, ...
    VariableNames = ["dates", "observed_PM25", "forecasted_PM25_5h"]);
writetable(Forecast_table, fullfile( project_dir, "results" , "forecasted_PM25_RFR_5h.csv"));
%Plot
figure;
plot(date_test, PM25_test, "b-", "LineWidth", 1);
hold on;
plot(date_test, forecasted_PM25_5h, "r--", "LineWidth", 1);
legend("Observed PM2.5", "Forecasted PM2.5")
xlabel("Dates");
ylabel("PM2.5 concentration (µg/m³)");
grid on;
saveas(gcf, fullfile(project_dir, "visualizations", "PM2.5_RFR_model.pdf"));

%%test 
% first, we test the lag in the predicted values
max_lag = 15;

lags = -max_lag:max_lag;
correlations = NaN(size(lags));

for i = 1:length(lags)

    k = lags(i);

    if k > 0
        a = PM25_test(1:end-k);
        b = forecasted_PM25_5h(1+k:end);

    elseif k < 0
        a = PM25_test(1-k:end);
        b = forecasted_PM25_5h(1:end+k);

    else
        a = PM25_test;
        b = forecasted_PM25_5h;
    end

    correlations(i) = corr(a(:),b(:),"Rows","complete");
end

[best_corr,idx] = max(correlations);
correlation_t0 = correlations(16)

fprintf("Best lag: %d hours\n",lags(idx));
fprintf("maximal correlation  : %.3f\n",best_corr);

figure;
plot(lags,correlations,"go-");
xlabel("lag (hours)");
ylabel("Correlation");
title("Temporal shift RFR");
grid on;
saveas(gcf, fullfile(project_dir, "visualizations", "correlation_RFR_model.pdf"));

% then we compute the importance of each component of the model 

importance = predictorImportance(Random_forest_model);

importance_ratio = importance / sum(importance);
figure;
bar(importance_ratio);
xlabel("Predictor");
ylabel("Importance");
title("Random Forest Predictor Importance");
xticks(1:numel(importance));
xticklabels(X_train.Properties.VariableNames);

axis = gca;
axis.TickLabelInterpreter = "none";
xtickangle(45);
grid on;
saveas(gcf, fullfile(project_dir, "visualizations", "RFR_predictors_importance.pdf"));

% computing statistical metrics 
residual = PM25_test - forecasted_PM25_5h ;
RMSE = sqrt(mean(residual.^2, "omitnan"));
MAE = mean(abs(residual), "omitnan");
R2 = 1 - sum(residual.^2, "omitnan") / ...
    sum((PM25_test - mean(PM25_test, "omitnan")).^2, "omitnan");


% saving the statistical metrics in a result file
metricsFile = fullfile(project_dir, "results", "RFR_statistical_metrics.txt");
fid = fopen(metricsFile, "w");

fprintf(fid, "Statistical metrics for Random Forest Regression model\n");
fprintf(fid, "RMSE: %.4f\nMAE: %.4f\nR2: %.4f\n", RMSE, MAE, R2);
fclose(fid);