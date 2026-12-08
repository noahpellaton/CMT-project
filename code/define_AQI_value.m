function define_AQI_value(concentrations)
  
    AQI_Breakpoints = [0 50;51 100;101 150;151 200; 201 300;301 400; 401 500];

    concentration_limits = [0 12; 12.1 35.4; 35.5 55.4; 55.5 150.4; 150.5 250.4; 250.5 350.4; 350.5 500.4];

    AQI_labels = {'Good', 'Moderate', 'Unhealthy for Sensitive Groups', ...
        'Unhealthy', 'Very Unhealthy', 'Hazardous'};
    
    concentration_means = zeros(size(concentrations));
    I_high = zeros(size(concentrations));
    I_low = zeros(size(concentrations));
    C_high = zeros(size(concentrations));
    C_low = zeros(size(concentrations));


    % compute mean values in the last 24 hours
    for i = 1 : length(concentrations)
        if i <= 24
            last_hours = concentrations(1:i);
            concentration_means(i) = mean(last_hours);

        elseif i > 24
            last_24h = concentrations(i-23:i);
            concentration_means(i) = mean(last_24h,"omitnan");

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
    edit data/AQI_parameters.csv
    AQI_table = table(I_high,I_low,C_high, C_low, concentration_means,...
        VariableNames = ["I_high", "I_low", "C_high", "C_low", "Mean_24h"]);
    writetable(AQI_table, "data/AQI_parameters.csv");
    