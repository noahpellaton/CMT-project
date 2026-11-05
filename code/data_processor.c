#include <stdio.h>
#include <stdlib.h>
#include <string.h>


struct Mesurment{
    char * location;
    double PM2_5Concentration;
}

int ReadLine(char * line, struct Mesurment * mesurment){
    char * p = line;
    char * virgule = NULL;
    for(int i = 0; i < 18; i++){
        virgule = strchr(p, ',');
        if (virgule == NULL){
            printf("unavaible line");
            return 0;
        }
        if(i==5){
            mesurment->PM2_5Concentration = atof(virgule);
            return 0;
        }
        if(i==17){
            mesurment -> location =atof(virgule);
        }
        p=virgule+1;
    }
}

int ReadFile(char * FileName, struct Mesurment * table, int longueur){
        char path[1024]; 
        snprintf(path,sizeof(path),"%s/%s","data", FileName);
        FILE * file = fopen(path,"r");
        if (file == NULL) {
            printf("Error opening file %s\n", path);
            return -1;
        }
        int n = 0;
        char buffer[35600];
        while(fget(buffer,35600, file) != NULL){
            if (n >= longueur) break;
            int isok = ReadLine(buffer, &table[n]);
            if (isok) n = n+1;
        }

    }

