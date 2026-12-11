clear;
clc;
project_dir = fileparts(fileparts(mfilename("fullpath")));
load(fullfile(project_dir,"Variable_ARIMA.mat"));

% visualization of seasonal trend and temperature dependence

boxplot(PM25_concentration,Month, "Symbol","");
xlabel("Month");
ylabel("PM 2.5 Concentration (μg/m3)");
title("Air Quality by Month");
xticks(1:12);
xticklabels({'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun','Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'});
grid on

if ~exist(fullfile(project_dir, "visualisation"), "dir")
    mkdir(fullfile(project_dir, "visualisation"));
end
saveas(gcf, fullfile(project_dir, "visualisation", "Air_quality_by_month.pdf"))

% Temperature dependence 
Temperature_valid = Temperatures(valid);

y_edges =  0:10:400;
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
title("Temperature vs. PM2.5 concentration");


xlim([-20 43]);
ylim([0 400]);
set(gca, 'FontSize', 12);

