#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define MAX_TABLE_LENGTH 35100

struct Mesurment{
    char location[256];
    double PM2_5Concentration;
};

void showMesurment(struct Mesurment * mesurment){
    printf("location: %s, PM2.5 Concentration: %f\n", mesurment->location, mesurment->PM2_5Concentration);
}

int ReadLine(char * line, struct Mesurment * mesurment){
    char * p = line;
    char * virgule = NULL;
    for(int i = 0; i < 17; i++){
        virgule = strchr(p, ',');
        if (virgule == NULL){
            printf("unavaible line\n");
            return 0;
        }
        if(i==5){
            mesurment->PM2_5Concentration = atof(p);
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
        }
        p=virgule+1;

    }
    return 1;
}

int ReadFile(char * FileName, struct Mesurment * table, int longueur){
    printf("FICHIER OUVERT\n");
    char path[1024]; 
    snprintf(path,sizeof(path),"%s/%s","data", FileName);
    FILE * file = fopen(path,"r");
    if (file == NULL) {
        printf("Error opening file %s\n", path);
        return -1;
    }
    int n = 0;
    char buffer[MAX_TABLE_LENGTH];
    while(fgets(buffer, MAX_TABLE_LENGTH, file) != NULL){
        if (n >= longueur) break;
        int isok = ReadLine(buffer, &table[n]);
        if (isok) n = n+1;
    }
    fclose(file);
    return n;

    }

int main(){
    printf("debut du programme\n");
    struct Mesurment * table = malloc(MAX_TABLE_LENGTH * sizeof(struct Mesurment));
    int nbData = ReadFile("Wanliu.csv", table, MAX_TABLE_LENGTH);
    printf("Nombre de mesures : %d\n", nbData);
    int nbafficher = 100;
    for(int i = 0; i < nbafficher; i++){
    showMesurment(&table[i]);  
    }
    return 0;

}