# configuration
alias matlab=C:/Users/Noah/Programm/bin/matlab.cmd

# compile of C programs
gcc -Wall -O2 -o data_processor.exe data_processor2c -lm
gcc -Wall -O2 -o AQI.exe AQI.c -lm

# 1. Option 1: pass data through files
./data_processor.exe

# execute ARIMA model in MATLAB 
matlab -batch "run('define_ARIMA_values.mlx')"
matlab -batch "run('date_setting.mlx')"
matlab -batch  "run('model_ARIMA.mlx')"

# calcule AQI values for first model 
.\AQI.exe

# save result for first model

cp AQI.csv AQI_model1.csv

# same process for second model

matlab -batch "run('define_forest_values.mlx')"
matlab -batch "run('forest_model.mlx')"

# AQI values for second model 
.\AQI.exe

# save result for second model
cp AQI.csv AQI_model2.csv

# compare results 
matlab -batch "run('compare_models.mlx')"