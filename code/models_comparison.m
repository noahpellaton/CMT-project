% This script compares both AQI results, and plot the diffrences over time,
% graphic saved in "visualizations/AQI_model_comparison.pdf".
% It also calculates the correlation between models
% And set alarm messages and time of the alarm. Saves it in "results/Alarm_ARIMA.csv" and in "results/Alarm_RFR.csv".

project_dir = fileparts(fileparts(mfilename("fullpath")));
ARIMA = readtable(fullfile(project_dir, "results", "AQI_ARIMA.csv"));
random_forest = readtable(fullfile(project_dir, "results","AQI_RFR.csv"));

ARIMA_AQI = ARIMA.AQI ;
Random_forest_AQI = random_forest.AQI;

mean_ARIMA_AQI = mean(ARIMA_AQI)
mean_RFR_AQI = mean(Random_forest_AQI)
ARIMA_dates = ARIMA.date;
Random_forest_dates = random_forest.date;

% plot to see the difference between the two models


plot(ARIMA_dates, ARIMA_AQI, "LineWidth", 1.5);
hold on;
plot(Random_forest_dates, Random_forest_AQI, 'LineWidth', 1.5);
legend("ARIMA", "RFR", "Location", "best");
xlabel("Date");
ylabel("AQI");
grid on;
saveas(gcf, fullfile(project_dir, "visualizations", "AQI_model_comparisons.pdf"));
hold off


% find common dates 
[common_dates, idx_ARIMA, idx_RF] = intersect( ...
    ARIMA_dates, Random_forest_dates);

% keep AQI values where dates are the same
ARIMA_AQI_correlation = ARIMA_AQI(idx_ARIMA);
Random_forest_correlation = Random_forest_AQI(idx_RF);

% correlation
correlation = corr(Random_forest_correlation(:),ARIMA_AQI_correlation(:));

fprintf("number of common dates : %d\n", length(common_dates));
fprintf("correlation between models : %.3f\n", correlation);

% assignment of label for AQI

AQI_Breakpoints = [0 50;51 100;101 150;151 200; 201 300;301 400; 401 500];
AQI_label = ["Good", "Moderate", "low risks", "Unhealthy", "Very unhealthy", "Hazardous", "Very hazardous" ];
ARIMA_AQI_label = strings(size(ARIMA_AQI));
size_ARIMA = length(ARIMA_AQI);
for i = 1 : size_ARIMA
    for j = 1:7
        if ARIMA_AQI(i) < AQI_Breakpoints(j,2)
            ARIMA_AQI_label(i) = AQI_label(j);
            break;
        end
    end
end
    
ARIMA.label = ARIMA_AQI_label;
writetable(ARIMA, fullfile(project_dir,"results","AQI_ARIMA.csv"));

size_forest = length(Random_forest_AQI);
forest_AQI_label = strings(size(Random_forest_AQI));

for i = 1 : size_forest
    for j = 1:7
        if Random_forest_AQI(i) < AQI_Breakpoints(j,2)
            forest_AQI_label(i) = AQI_label(j);
            break;
        end
    end
end

random_forest.label = forest_AQI_label;
writetable(random_forest,fullfile(project_dir, "results","AQI_RFR.csv"));

% set alarm for ARIMA 

very_hazardous_idx_ARIMA = (ARIMA_AQI_label == "Very hazardous");
hazardous_idx_ARIMA = (ARIMA_AQI_label == "Hazardous");


very_hazardous_dates_ARIMA = ARIMA_dates(very_hazardous_idx_ARIMA);
hazardous_dates_ARIMA = ARIMA_dates(hazardous_idx_ARIMA);

high_pollution_idx_ARIMA = very_hazardous_idx_ARIMA | ...
    hazardous_idx_ARIMA;

high_pollution_dates_ARIMA = [very_hazardous_dates_ARIMA; hazardous_dates_ARIMA];

Alarm_ARIMA = strings(size(high_pollution_dates_ARIMA));

labels = ARIMA_AQI_label(high_pollution_idx_ARIMA);

Alarm_ARIMA(labels == "Hazardous") = "The air is hazardous. One may go out only if necessary";
Alarm_ARIMA(labels == "Very hazardous") = "The air is very hazardous. One must not go out if not mandatory, The companies should reduce their emission for the next hours";

[high_pollution_dates_ARIMA, sort_idx_ARIMA] = sort(high_pollution_dates_ARIMA);

Alarm_ARIMA = Alarm_ARIMA(sort_idx_ARIMA);


Table_ARIMA = table(high_pollution_dates_ARIMA, Alarm_ARIMA, ...
    VariableNames =["date", "alarm"]);
writetable(Table_ARIMA, fullfile(project_dir,"results","high_pollution_ARIMA.csv"));

% Set alarm for Random Forest regression

very_hazardous_idx_RF = (forest_AQI_label == "Very hazardous");
hazardous_idx_RF = (forest_AQI_label == "Hazardous");


very_hazardous_dates_RF = Random_forest_dates(very_hazardous_idx_RF);
hazardous_dates_RF = Random_forest_dates(hazardous_idx_RF);

high_pollution_dates_RF= [very_hazardous_dates_RF; hazardous_dates_RF];

high_pollution_idx_RF = very_hazardous_idx_RF | hazardous_idx_RF;

Alarm_RF = strings(size(high_pollution_dates_RF));

labels_RF = forest_AQI_label(high_pollution_idx_RF);


Alarm_RF(labels_RF == "Hazardous") = "The air is hazardous. One may go out only if necessary";
Alarm_RF(labels_RF == "Very hazardous") = "The air is very hazardous. One must not go out if not mandatory, Please reduce emission for the next hours";

[high_pollution_dates_RF,sort_idx_RF] = sort(high_pollution_dates_RF);

Alarm_RF = Alarm_RF(sort_idx_RF);

Table_RF = table(high_pollution_dates_RF, Alarm_RF, ...
    VariableNames =["date", "alarm"]);
writetable(Table_RF, fullfile(project_dir,"results","high_pollution_RF.csv"));