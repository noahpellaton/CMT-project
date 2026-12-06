function f = define_AQI_value(concentration)
    
    AQI_Breakpoints = [50, 100, 150, 200, 300, 500];
    concentration_limits = [12, 35.4, 55.4, 150.4, 250.4, 350.4, 500.4];

    AQI_labels = {'Good', 'Moderate', 'Unhealthy for Sensitive Groups', ...
        'Unhealthy', 'Very Unhealthy', 'Hazardous'};
   

end