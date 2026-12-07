#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#define MAX_TABLE_LENGTH 35100


double ConvertTime(int year, int month, int day, int hour) {
    // Time convertiser 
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
    // definition of the variable of intrest 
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

    char * p = line;
    char * virgule = NULL;
    int year, month, day, hour;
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
        if(i==5){// find PM2.5
            mesurment->PM2_5Concentration = atof(p);
        }
        if (i==11){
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
    // read file
    printf("FICHIER OUVERT\n"); //test to chech that the file is open 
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
        // ignore header 

        int isok = ReadLine(buffer, &table[n]);
        if (isok) n = n+1;
    }
    fclose(file);
    return n;

    }

    int WriteFile(char *FileName, struct Mesurment *table, int nbData) {

    FILE *file = fopen(FileName, "w");

    if(file == NULL) {
        printf("Erreur lors de la creation du fichier\n");
        return -1;
    }

    // En-tête du fichier CSV
    fprintf(file, "Time,PM25,Temperature, Month\n");

    for(int i = 0; i < nbData; i++) {

        // On ignore les valeurs manquantes
        if(table[i].PM2_5Concentration >0) {

            fprintf(file, "%.0f,%.2f,%.2f, %d\n",
                    table[i].time,
                    table[i].PM2_5Concentration,
                    table[i].temperature,
                    table[i].Month);
        }
    }

    fclose(file);

    printf("Fichier %s cree avec succes !\n", FileName);

    return 1;
}

int main(){
    printf("debut du programme\n");
    // séparer par stations
    char *stations[] = {"Aotizhongxin.csv", "Changping.csv", "Dingling.csv", "Dongsi.csv", "Guanyuan.csv",
        "Gucheng.csv", "Huairou.csv", "Nongzhanguan.csv", "Shunyi.csv", "Tiantan.csv", "Wanliu.csv", "Wanshouxigong.csv"};
    int nbStations = 12; 
    
    struct Mesurment * table = malloc(MAX_TABLE_LENGTH * sizeof(struct Mesurment));
    if (table == NULL) {
        printf("Erreur d'allocation memoire\n");
        return 1;
    }

    // traitement individuel des stations
    for(int i = 0; i < nbStations; i++){
        printf("\nTraitement de %s\n", stations[i]);

        int nbData = ReadFile(stations[i], table, MAX_TABLE_LENGTH);  
        if(nbData <= 0){
            printf("Erreur de lecture de %s\n", stations[i]);
            continue;
        }

        printf("Nombre de mesures : %d\n", nbData);

         // nom du fichier de sortie : data/PM25_<station>.csv
        char nomStation[256];
        strncpy(nomStation, stations[i], sizeof(nomStation) - 1);
        nomStation[sizeof(nomStation) - 1] = '\0';
        char *point = strrchr(nomStation, '.');
        if (point != NULL) *point = '\0';          // enlève ".csv"
        
        char filename[512];
        snprintf(filename, sizeof(filename), "data/PM25_%s.csv", nomStation);

        int nbafficher = 100;
        if (nbData < nbafficher) nbafficher = nbData;
        printf("Premieres mesures de %s :\n", stations[i]);
        for(int k = 0; k < nbafficher; k++){
            showMesurment(&table[k]);
        }

        WriteFile(filename, table, nbData);         // un fichier par station
    }
    free(table);
    return 0;
    
}   