# This script compiles the C files. 
#Run it before "./script.sh"
echo "creating bin directory..."
mkdir -p bin
cd "$(dirname "$0")"
echo "Compiling C programs..."
gcc -Wall -O2 -o /data_processor.exe ../code/data_processor.c -lm
gcc -Wall -O2 -o /AQI.exe ../code/AQI.c -lm
