%[text] # define variable for ARIMA model
clear;
clc;

fprintf("Le path run est : ")
disp(pwd) %[output:1d4cc1ef]
project_dir = fileparts(fileparts(which("fullpath")));
data = readtable(fullfile(project_dir, "results", "PM25.csv"));

PM25_concentration = data.PM25;

hours = data.Time; 
Month = data.Month;
start_date = datetime(2013,3,1);
dates = start_date + hours/24;
valid = ~isnan(PM25_concentration);

dates_valid = dates(valid); 
concentration_valid = PM25_concentration(valid); 

Temperatures = data.Temperature;

save("Variable_ARIMA.mat");

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright","rightPanelPercent":43.8}
%---
%[output:1d4cc1ef]
%   data: {"dataType":"text","outputData":{"text":"C:\\Users\\Noah\\OneDrive - epfl.ch\\ctm\\CTM ba3\\projet\\CMT-project\n","truncated":false}}
%---
