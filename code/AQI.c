#include <stdio.h>
#include <stdlib.h>
# include <time.h>
# define MAX_TABLE_LENGTH 34000

// in this file we compute the Air Quality Index at a given time, to set an alarm if the AQI is > 200 ...

struct AQI_parameters {
    char date[30];
    double I_high;
    double I_low;
    double C_high;
    double C_low;
    double C;
    double AQI;

};

double AQI_calculator(double I_high,double I_low,double C_high,double C_low,double C){
    double AQI = (I_high - I_low)/(C_high - C_low) * (C - C_low) + I_low;
    return AQI;
}

int read_file(char * FileName, struct AQI_parameters * table, int longueur){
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
    int count = 0;
    while (fgets(buffer, MAX_TABLE_LENGTH, file) != NULL && count < longueur) {
        if (ReadLine(buffer, &table[count])) {
            table[count].AQI = AQI_calculator(
                table[count].I_high,
                table[count].I_low, 
                table[count].C_high, 
                table[count].C_low, 
                table[count].C);
            count++;
        }
    }
    fclose(file);
    return count;
};

int ReadLine(char *line, struct AQI_parameters *parameters) {
    
    // Read one CSV line
    int result = scanf(line,"%[^,],%lf,%lf,%lf,%lf,%lf",  
    parameters->date,
    &parameters->I_high,
    &parameters-> I_low,
    &parameters->C_high,
    &parameters->C_low,
    &parameters->C);
    return (result == 6);
}

int main(){

     struct AQI_parameters *table = malloc(MAX_TABLE_LENGTH * sizeof(struct AQI_parameters));
    // calculate AQI for random forest regression model
    read_file("AQI_parameters.csv", table, MAX_TABLE_LENGTH);

    ReadLine("AQI_parameters.csv", table);
    
    return 0;

}


