#include <stdio.h>

// in this file we compute the Air Quality Index at a given time, to set an alarm if the AQI is > 200 ...

double Ihigh;
double Ilow;
double Chigh;
double Clow;
double C;

double AQI_calculator_24h(double I_high,double I_low,double C_high,double C_low,double C,){
    double AQI = (Ihigh - Ilow)/(Chigh - Clow) * (C - C_low) + I_low;
    return AQI;
}

