%% Seasonal Trend Temperature

% It uses "data/PM25.csv" and "Variable_ARIMA.mat" to visualize monthly trends,
% computes the visualization of PM2.5 concentration as a function of temperatures
% It also saves graphics in "./visualizations/PM2.5_by_month.pdf" and "./visualizations/Temperature_vs_concentrations.pdf"

clear;
clc;
project_dir = fileparts(fileparts(mfilename("fullpath")));
load(fullfile(project_dir,"Variable_ARIMA.mat"));

% visualization of seasonal trend and temperature dependence
figure;
boxplot(PM25_concentration,Month, "Symbol","");
xlabel("Month");
ylabel("PM 2.5 Concentration (μg/m3)");
title("PM2.5 concentration by month");
xticks(1:12);
ylim([0 500]);
xticklabels({'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun','Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'});
grid on

saveas(gcf, fullfile(project_dir, "visualizations", "PM2.5_by_month.pdf"));

% Temperature dependence 
Temperature_valid = Temperatures(valid);

y_edges =  0:10:600;
x_edges  = -20:2:40;   
N = histcounts2(Temperature_valid, concentration_valid, x_edges, y_edges); 

x_centers = x_edges(1:end-1) + 5;
y_centers = y_edges(1:end-1) + 1;

figure;
imagesc(x_centers, y_centers, N');
colormap(flipud(hot));
colorbar;
ylabel("PM2.5 concentration (µg/m³) ");
xlabel("Temperature (celsuis degree)");
title("Temperature vs. PM2.5 concentrations");

xlim([-20 43]);
ylim([0 600]);


saveas(gcf, fullfile(project_dir, "visualizations", "Temperature_vs_concentrations.pdf"));