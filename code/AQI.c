#include <stdio.h>
#include <stdlib.h>
# include <time.h>
# define MAX_TABLE_LENGTH 34000

// in this file we compute the Air Quality Index at a given time, to set an alarm if the AQI is > 200 ...

double ConvertTime(int year, int month, int day, int hour) {
    // Convert date into hours since March 1, 2013
    struct tm date = {0};
    date.tm_year = year - 1900;
    date.tm_mon = month - 1;
    date.tm_mday = day;
    date.tm_hour = hour;

    time_t t = mktime(&date);

    struct tm start = {0};
    start.tm_year = 2013 - 1900;
    start.tm_mon = 2;
    start.tm_mday = 1;
    start.tm_isdst = -1;
    time_t t0 = mktime(&start);
    return difftime(t, t0) / 3600.0;
}


struct Mesurment{
    
    double date;
    double observed_PM25;
    double forecasted_PM25;

}

double AQI_calculator(double I_high,double I_low,double C_high,double C_low,double C){
    double AQI = (I_high - I_low)/(C_high - C_low) * (C - C_low) + I_low;
    return AQI;
}

int read_file(char * FileName, struct Mesurment * table, int longueur){
    char path[1024]; 
    snprintf(path,sizeof(path),"data/%s", FileName);
    FILE * file = fopen(path,"r");
    if (file == NULL) {
        printf("Error opening file %s\n", path);
        return -1;
    }
    char buffer[MAX_TABLE_LENGTH];
    if (fgets(buffer, MAX_TABLE_LENGTH, file) == NULL) {
       fclose(file);
       return 0;
    }
int main(){

   double Ihigh;
    double Ilow;
    double Chigh;
    double Clow;
    double C; 

    // calculate AQI for random forest regression model
    red_file("data/forecasted_PM25_forest_5h.csv", table, MAX_TABLE_LENGTH);




 

}


