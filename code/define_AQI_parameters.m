% MATLAB function that calculates the parameters required for the Air Quality Index computation. 
% It takes into account the real values of the last 19 hours and the forecasted concentration over the next 5 hours.

function define_AQI_parameters(forecasted_concentrations, mesure_concentrations, dates, model)
   
    project_dir = fileparts(fileparts(mfilename("fullpath")));

    AQI_Breakpoints = [0 50;51 100;101 150;151 200; 201 300;301 400; 401 500];

    concentration_limits = [0 12; 12.1 35.4; 35.5 55.4; 55.5 150.4; 150.5 250.4; 250.5 350.4; 350.5 500.4];

    
    concentration_means = zeros(size(forecasted_concentrations));
    I_high = zeros(size(forecasted_concentrations));
    I_low = zeros(size(forecasted_concentrations));
    C_high = zeros(size(forecasted_concentrations));
    C_low = zeros(size(forecasted_concentrations));


    % compute mean values in the last 24 hours
    for i = 1 : length(forecasted_concentrations)
        if i <= 19
            past_concentrations = mesure_concentrations(1:i);
            futur_concentrations = forecasted_concentrations(i+1:i+5);
            total = [past_concentrations ;futur_concentrations ];
            concentration_means(i) = mean(total, "omitnan");
        
        elseif i > length(forecasted_concentrations) - 5
            past_concentrations = mesure_concentrations(i-19:i-1);
            futur_concentrations = forecasted_concentrations(i:end);
            total = [past_concentrations; futur_concentrations];
            concentration_means(i) = mean(total, "omitnan");

        else
            past_concentrations  = mesure_concentrations(i-19:i);
            futur_concentrations = forecasted_concentrations(i+1:i+5);
            total = [past_concentrations; futur_concentrations];
            concentration_means(i) = mean(total, "omitnan");

        end
        for j = 1:length(concentration_limits)

            if concentration_means(i) < concentration_limits(j,2)
                I_high(i) = AQI_Breakpoints(j,2);
                I_low(i) = AQI_Breakpoints(j,1);
                C_high(i) = concentration_limits(j,2);
                C_low(i) = concentration_limits(j,1);
                break;

            elseif concentration_means(i) > 500.4
                I_high(i) = AQI_Breakpoints(7,2);
                I_low(i) = AQI_Breakpoints(7,1);
                C_high(i) = concentration_limits(7,2);
                C_low(i) = concentration_limits(7,1);
                break;
            end
        end


    end
    % you may receive a prompt asking you to create a new file, accept it
    if model == "ARIMA"
        AQI_table = table(dates,I_high,I_low,C_high, C_low, concentration_means,...
            VariableNames = ["date", "I_high", "I_low", "C_high", "C_low", "Mean_24h"]);
        writetable(AQI_table, fullfile(project_dir, "results", "AQI_parameters_ARIMA.csv"));
    elseif model == "RFR"
        AQI_table = table(dates,I_high,I_low,C_high, C_low, concentration_means,...
            VariableNames = ["date", "I_high", "I_low", "C_high", "C_low", "Mean_24h"]);
        writetable(AQI_table, fullfile(project_dir, "results", "AQI_parameters_RFR.csv"));  
    end