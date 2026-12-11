%[text] # define variable for ARIMA model
clear;
clc; %[output:3dafdf66] %[output:3636124b]

project_dir = fileparts(fileparts(mfilename("fullpath")));
data = readtable(fullfile(project_dir, "results", "PM25.csv")); %[output:09bd18dd]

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

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"onright","rightPanelPercent":37}
%---
%[output:3dafdf66]
%   data: {"dataType":"text","outputData":{"text":"\n% comparison of the two models\n\nproject_dir = fileparts(fileparts(mfilename(\"fullpath\")));\nARIMA = readtable(fullfile(project_dir, \"results\", \"AQI_ARIMA.csv\"));\nrandom_forest = readtable(fullfile(project_dir, \"results\",\"AQI_forest.csv\"));\n\nARIMA_AQI = ARIMA.AQI ;\nRandom_forest_AQI = random_forest.AQI;\n\n\nARIMA_dates = ARIMA.date;\nRandom_forest_dates = random_forest.date;\n\n% plot to see the difference between the two models\n\n\nplot(ARIMA_dates, ARIMA_AQI, 'LineWidth', 1.5);\nhold on;\nplot(Random_forest_dates, Random_forest_AQI, 'LineWidth', 1.5);\nlegend(\"ARIMA\", \"Random Forest\", \"Location\", \"best\");\nxlabel(\"Date\");\nylabel(\"AQI\");\ngrid on;\nsaveas(gcf, fullfile(project_dir, \"visualisation\", \"AQI_model_comparisons\"));\n% correlation\n\n\n% find common dates \n[common_dates, idx_ARIMA, idx_RF] = intersect( ...\n    ARIMA_dates, Random_forest_dates);\n\n% keep AQI values where dates are the same\nARIMA_AQI_correlation = ARIMA_AQI(idx_ARIMA);\nRandom_forest_correlation = Random_forest_AQI(idx_RF);\n\n\ncorrelation = corr(Random_forest_correlation(:),ARIMA_AQI_correlation(:));\n\nfprintf(\"number of common dates : %d\\n\", length(common_dates));\nfprintf(\"correlation between models : %.3f\", correlation);\n\n% assignment of label for AQI\n\n AQI_Breakpoints = [0 50;51 100;101 150;151 200; 201 300;301 400; 401 500];\n AQI_label = [\"Good\", \"Moderate\", \"low risks\", \"Unhealthy\", \"Very unhealthy\", \"Hazardous\", \"Very hazardous\" ];\n ARIMA_AQI_label = strings(size(ARIMA_AQI));\n size_ARIMA = length(ARIMA_AQI);\nfor i = 1 : size_ARIMA\n    for j = 1:7\n        if ARIMA_AQI(i) < AQI_Breakpoints(j,2)\n            ARIMA_AQI_label(i) = AQI_label(j);\n            break;\n        end\n    end\nend\n    \nARIMA.label = ARIMA_AQI_label;\nwritetable(ARIMA, fullfile(project_dir,\"results\",\"AQI_ARIMA.csv\"));\n\nsize_forest = length(Random_forest_AQI);\nforest_AQI_label = strings(size(Random_forest_AQI));\n\nfor i = 1 : size_forest\n    for j = 1:7\n        if Random_forest_AQI(i) < AQI_Breakpoints(j,2)\n            forest_AQI_label(i) = AQI_label(j);\n            break;\n        end\n    end\nend\n\nrandom_forest.label = forest_AQI_label;\nwritetable(random_forest,fullfile(project_dir, \"results\",\"AQI_forest.csv\"));\n\n% set alarm for ARIMA \n\nvery_hazardous_idx_ARIMA = (ARIMA_AQI_label == \"Very hazardous\");\nhazardous_idx_ARIMA = (ARIMA_AQI_label == \"Hazardous\");\n\n\nvery_hazardous_dates_ARIMA = ARIMA_dates(very_hazardous_idx_ARIMA);\nhazardous_dates_ARIMA = ARIMA_dates(hazardous_idx_ARIMA);\n\nhigh_pollution_idx_ARIMA = very_hazardous_idx_ARIMA | ...\n    hazardous_idx_ARIMA;\n\nhigh_pollution_dates_ARIMA = [very_hazardous_dates_ARIMA; hazardous_dates_ARIMA];\n\nAlarm_ARIMA = strings(size(high_pollution_dates_ARIMA));\n\nlabels = ARIMA_AQI_label(high_pollution_idx_ARIMA);\n\nAlarm_ARIMA(labels == \"Hazardous\") = \"The air is hazardous. One may go out only if necessary\";\nAlarm_ARIMA(labels == \"Very hazardous\") = \"The air is very hazardous. One must not go out if not mendatory, The companies should reduce their emission for the next hours\";\n\n[high_pollution_dates_ARIMA, sort_idx_ARIMA] = sort(high_pollution_dates_ARIMA);\n\nAlarm_ARIMA = Alarm_ARIMA(sort_idx_ARIMA);\n\n\nTable_ARIMA = table(high_pollution_dates_ARIMA, Alarm_ARIMA, ...\n    VariableNames =[\"date\", \"alarm\"]);\nwritetable(Table_ARIMA, fullfile(project_dir,\"results\",\"high_pollution_ARIMA.csv\"));\n\n% Set alarm for Random Forest regression\n\nvery_hazardous_idx_RF = (forest_AQI_label == \"Very hazardous\");\nhazardous_idx_RF = (forest_AQI_label == \"Hazardous\");\n\n\nvery_hazardous_dates_RF = Random_forest_dates(very_hazardous_idx_RF);\nhazardous_dates_RF = Random_forest_dates(hazardous_idx_RF);\n\nhigh_pollution_dates_RF= [very_hazardous_dates_RF; hazardous_dates_RF];\n\nhigh_pollution_idx_RF = very_hazardous_idx_RF | hazardous_idx_RF;\n\nAlarm_RF = strings(size(high_pollution_dates_RF));\n\nlabels_RF = forest_AQI_label(high_pollution_idx_RF);\n\n\nAlarm_RF(labels_RF == \"Hazardous\") = \"The air is hazardous. One may go out only if necessary\";\nAlarm_RF(labels_RF == \"Very hazardous\") = \"The air is very hazardous. One must not go out if not mendatory, The companies should reduce their emission for the next hours\";\n\n[high_pollution_dates_RF,sort_idx_RF] = sort(high_pollution_dates_RF);\n\nAlarm_RF = Alarm_RF(sort_idx_RF);\n\nTable_RF = table(high_pollution_dates_RF, Alarm_RF, ...\n    VariableNames =[\"date\", \"alarm\"]);\nwritetable(Table_RF, fullfile(project_dir,\"results\",\"high_pollution_RF.csv\"));\n","truncated":false}}
%---
%[output:3636124b]
%   data: {"dataType":"text","outputData":{"text":"C:\\Users\\Noah\\OneDrive - epfl.ch\\ctm\\CTM ba3\\projet\\CMT-project\\code\\models_comparison.m\n","truncated":false}}
%---
%[output:09bd18dd]
%   data: {"dataType":"error","outputData":{"errorType":"runtime","text":"Error using <a href=\"matlab:matlab.lang.internal.introspective.errorDocCallback('readtable', 'C:\\Users\\Noah\\OneDrive - epfl.ch\\ctm\\CTM ba3\\toolbox\\matlab\\io\\tabular\\iofun\\readtable.m', 22)\" style=\"font-weight:bold\">readtable<\/a> (<a href=\"matlab: opentoline('C:\\Users\\Noah\\OneDrive - epfl.ch\\ctm\\CTM ba3\\toolbox\\matlab\\io\\tabular\\iofun\\readtable.m',22,0)\">line 22<\/a>)\nUnable to find or open 'C:\\Users\\Noah\\AppData\\Local\\Temp\\results\\PM25.csv'. Check the path and filename or file permissions."}}
%---
