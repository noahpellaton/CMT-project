%% set target and train end date
% separates the dates into a training set and a test set for ARIMA. 
% You can change the forecast starting point here.
% It should be the same as "train_end_date" in "./code/RFR_model.m"

project_dir = fileparts(fileparts(mfilename("fullpath")));
load(fullfile(project_dir,"Variable_ARIMA.mat"));

% select the starting date of the forecasting here
train_end_date = datetime(2016,3,1,1,0,0);

% the target is the PM2.5 concentration in 5h
target = [PM25_concentration(6:end); NaN(5,1)]; 
target_dates = [dates(6:end); NaT(5,1)];


train_idx = target_dates < train_end_date;
test_idx = target_dates >= train_end_date;


dates_test = target_dates(test_idx);


save(fullfile(project_dir,"dates_separation.mat"));