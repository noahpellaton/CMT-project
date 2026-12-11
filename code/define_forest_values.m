%[text] # variable determinant
clear;
clc;
project_dir = fileparts(fileparts(mfilename("fullpath")));

data = readtable(fullfile(project_dir,"data", "Aotizhongxin.csv")); %[output:25c57ec4]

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

% a enlever si on arrive à eviter les problèmes de nan 
%valid_rows = ~isnat(date) & ~isnan(PM25) & ~isnan(PM10);
%date = date(valid_rows);
%PM25 = PM25(valid_rows);
%PM10 = PM10(valid_rows);
%Temperature = Temperature(valid_rows);
%Wind_speed = Wind_speed(valid_rows);
%Pressure = Pressure(valid_rows);
%Rain = Rain(valid_rows);


save(fullfile(project_dir,"variable_forest_model.mat"));

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright","rightPanelPercent":16.5}
%---
%[output:25c57ec4]
%   data: {"dataType":"warning","outputData":{"text":"Warning: Column headers from the file were modified to make them valid MATLAB identifiers before creating variable names for the table. The original column headers are saved in the VariableDescriptions property.\nSet 'VariableNamingRule' to 'preserve' to use the original column headers as table variable names."}}
%---
