%% define variable for ARIMA model
% This script uses "data/PM25.csv" to define different variables of interest for the forecasting with ARIMA.
% It saves them in "Variable_ARIMA.mat".


clear;
clc;

project_dir = fileparts(fileparts(mfilename("fullpath")));
data = readtable(fullfile(project_dir, "results", "PM25.csv"));

% Read PM25.csv from the project results folder


PM25_concentration = data.PM25;

hours = data.Time; 
Month = data.Month;
start_date = datetime(2013,3,1);
dates = start_date + hours/24;
valid = ~isnan(PM25_concentration);

dates_valid = dates(valid); 
concentration_valid = PM25_concentration(valid); 

Temperatures = data.Temperature;

save(fullfile(project_dir, "Variable_ARIMA.mat"));