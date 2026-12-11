# configuration
alias matlab=C:/Users/Noah/Programm/bin/matlab.cmd

# compile of C programs
gcc -Wall -O2 -o data_processor.exe data_processor.c -lm
gcc -Wall -O2 -o AQI.exe AQI.c -lm

# 1. Option 1: pass data through files
./data_processor.exe

# execute ARIMA model in MATLAB 
# define the variable that we will use in the ARIMA model
matlab -batch "run('define_ARIMA_values.mlx')"

#seasonal trend and temperature vizualization
matlab -batch "run('seasonal_trend&temperature.mlx')"

#separate the data into training and testing sets
matlab -batch "run('date_setting.mlx')"

#Run the ARIMA model
matlab -batch  "run('model_ARIMA.mlx')"

#define the variable that we will use in the forest model
matlab -batch "run('define_forest_values.mlx')"

#Rune the forest model
matlab -batch "run('forest_model.mlx')"
# calcule AQI values for both models
.\AQI.exe


# compare results 
matlab -batch "run('compare_models.mlx')"