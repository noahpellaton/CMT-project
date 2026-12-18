// In this script, you can select the station you want to work on.
// It processes the data to keep only the columns of interest for ARIMA.
// And saves the desired columns in a csv file : "data/PM25.csv"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#define MAX_TABLE_LENGTH 36000


double ConvertTime(int year, int month, int day, int hour) {
    // Time converter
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

    time_t t0 = mktime(&start);
    return difftime(t, t0) / 3600.0;
};
struct Mesurment{
    // definition of the variable of interest 
    char location[256];
    double PM2_5Concentration;
    double time;
    double temperature;
    int Month;
};

void showMesurment(struct Mesurment * mesurment){
    // print the time of the mesures and their PM2.5 concentration
    printf("Time: %.0f h, PM2.5: %.2f, Temperature: %.2f, Month : %d\n", mesurment->time, mesurment->PM2_5Concentration, mesurment->temperature, mesurment -> Month);
}

int ReadLine(char * line, struct Mesurment * mesurment){
    // we based us on sieprog.ch, gps exercice, for the structure of this function.
    char * p = line;
    char * virgule = NULL;
    int year = 0;
    int month = 0;
    int day = 0;
    int hour = 0;
    for(int i = 0; i < 17; i++){
        virgule = strchr(p, ',');
        if (virgule == NULL){
            printf("unavaible line\n");
            return 0;
        }
        if(i==1){ //find year
            year = atoi(p);
        }
        if(i==2){ // find month 
            month = atoi(p);
            mesurment -> Month = month;

        }
        if(i==3){ // find day
            day = atoi(p);
        }
        if(i==4){ // find hour 
            hour = atoi(p);
        }
        if(i==5){ // find PM2.5 concentration
            mesurment->PM2_5Concentration = atof(p);
        }
        if (i==11){ // find temperature
            mesurment->temperature = atof(p);
        }

        if(i==16){
            char* fin = strchr(virgule + 1, ',');
        
            if(fin == NULL) {
                fin = strchr(virgule + 1, '\n');
            }

            if(fin == NULL) {
                fin = virgule + 1 + strlen(virgule + 1);
            }
            int longueur = fin - (virgule + 1);
        
            strncpy(mesurment->location, virgule + 1, longueur);
            mesurment->location[longueur] = '\0';

        mesurment->time = ConvertTime(year, month, day, hour);
        }
        p=virgule+1;

    }
    return 1;
}


int ReadFile(char * FileName, struct Mesurment * table, int longueur){
    // read file, we based us on sieprog.ch for the structure of this functuion.
    printf("FILE OPENED\n"); //test to check that the file is open 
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
    
    int n = 0;
   
    
    while(fgets(buffer, MAX_TABLE_LENGTH, file) != NULL){
        if (n >= longueur) break;

        int isok = ReadLine(buffer, &table[n]);
        if (isok) n = n+1;
    }
    fclose(file);
    return n;

    }

    int WriteFile(char *FileName, struct Mesurment *table, int nbData) {

    FILE *file = fopen(FileName, "w");

    if(file == NULL) {
        printf("Error creating file\n");
        return -1;
    }

    // Header of csv file
    fprintf(file, "Time,PM25,Temperature, Month\n");

    for(int i = 0; i < nbData; i++) {

        // Omitting missing values
        if(table[i].PM2_5Concentration >0) {

            fprintf(file, "%.0f,%.2f,%.2f, %d\n",
                    table[i].time,
                    table[i].PM2_5Concentration,
                    table[i].temperature,
                    table[i].Month);
        }
    }

    fclose(file);

    printf("File %s sucessfully created\n", FileName);

    return 1;
}

int main(){
    printf("program started\n");

    //Choose the station you want to work on here. You must also change it in "code/define_RFR_values.m"
    char* station_name ="Dongsi.csv";
    
    struct Mesurment * table = malloc(MAX_TABLE_LENGTH * sizeof(struct Mesurment));

    int nbData = ReadFile(station_name, table, MAX_TABLE_LENGTH);  
    
    if (nbData >= 0) {
    printf("Number of measurements: %d\n", nbData);
    WriteFile("results/PM25.csv", table, nbData);
    }

    printf("First measurements of %s :\n", station_name);
    
    // showing the first measurment of the station to check that the data is correct
    showMesurment(table);
           
    
    free(table);
    return 0;
    
    }  