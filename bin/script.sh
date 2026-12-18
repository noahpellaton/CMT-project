# configuration
set -e
cd "$(dirname "$0")/.."

echo "removing old results..."
rm -f results/*
rm -f visualization/*

# for Linux users :
# PROJECT_DIR="$(pwd)"

#for Windows users:
PROJECT_DIR="$(pwd -W)"



# enter your own MATLAB installation path here 
MATLAB="C:\Program Files\MATLAB\R2026a\bin\matlab.exe"
# C:\Program Files\MATLAB\R2026a\bin\matlab.exe
# 1. Option 1: pass data through files


#error if MATLAB is not found

if [[ ! -f "$MATLAB" ]]; then
    echo "ERROR: MATLAB was not found at:"
    echo "$MATLAB"
    echo "Please check your MATLAB installation path."
    exit 1
fi

# error if the c files have not been compiled
if [[ ! -f "bin/data_processor.exe" || ! -f "bin/AQI.exe" ]]; then
    echo "ERROR: C programs have not been compiled."
    echo "Please run the compile.sh script first."
    exit 1
fi
# execute ARIMA model in MATLAB $
./bin/data_processor.exe

echo "defining variable needed for the ARIMA model"
"$MATLAB" -batch "cd('$PROJECT_DIR'); run('code/define_ARIMA_values.m')"

echo "Visualizing seasonal trend and temperature"
"$MATLAB" -batch "cd('$PROJECT_DIR'); addpath('code'); run('code/seasonal_trend_temperature.m')"

echo "Separating data into training and testing sets"
"$MATLAB" -batch "cd('$PROJECT_DIR'); run('code/date_setting.m')"

echo "Running the ARIMA model"
"$MATLAB" -batch  "cd('$PROJECT_DIR'); run('code/model_ARIMA.m')"

echo "Defining variables for the Random Forest Regression model"
"$MATLAB" -batch "cd('$PROJECT_DIR'); run('code/define_RFR_values.m')"

echo "Running the Random Forest regression model"
"$MATLAB" -batch "cd('$PROJECT_DIR'); run('code/RFR_model.m')"

echo "Calculating AQI values for both models"
./bin/AQI.exe


echo "Comparing results"
"$MATLAB" -batch "cd('$PROJECT_DIR'); run('code/models_comparison.m')"

echo "you can view the results in the 'results' folder and visualizations in the 'visualization' folder"