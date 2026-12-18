%% creating variable used by the RFR model
% uses one "data/{station_name}.csv" file to determine the variables needed by the RFR model. 
% and saves them in "variable_forest_model.mat"

clear;
clc;
project_dir = fileparts(fileparts(mfilename("fullpath")));

% we use directly the unprocessed csv file since we take into account
% almost all the parameters we have.
data = readtable(fullfile(project_dir,"data", "Dongsi.csv"));

year = data.year;
month = data.month;
day = data.day;
hour = data.hour;

dates = datetime(year, month, day, hour, 0, 0);
PM25 = data.PM2_5;


PM10 = data.PM10;
Temperature = data.TEMP;
Wind_speed = data.WSPM;
Pressure = data.PRES;
Rain = data.RAIN;


save(fullfile(project_dir,"variable_forest_model.mat"));