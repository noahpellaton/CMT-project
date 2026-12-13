%[text] # variable attribution 
clear;
clc;
project_dir = fileparts(fileparts(mfilename("fullpath")));

% we use directly the unprocessed csv file since we take into account
% almost all the parameters we have.
data = readtable(fullfile(project_dir,"data", "Dongsi.csv")); %[output:89aebd3d]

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

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright","rightPanelPercent":16.5}
%---
%[output:89aebd3d]
%   data: {"dataType":"error","outputData":{"errorType":"runtime","text":"Error using <a href=\"matlab:matlab.lang.internal.introspective.errorDocCallback('readtable', 'C:\\Users\\Noah\\OneDrive - epfl.ch\\ctm\\CTM ba3\\toolbox\\matlab\\io\\tabular\\iofun\\readtable.m', 22)\" style=\"font-weight:bold\">readtable<\/a> (<a href=\"matlab: opentoline('C:\\Users\\Noah\\OneDrive - epfl.ch\\ctm\\CTM ba3\\toolbox\\matlab\\io\\tabular\\iofun\\readtable.m',22,0)\">line 22<\/a>)\nUnable to find or open 'C:\\Users\\Noah\\AppData\\Local\\Temp\\data\\Dongsi.csv'. Check the path and filename or file permissions."}}
%---
