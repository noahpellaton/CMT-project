#include <stdio.h>
#include <stdlib.h>
# define MAX_TABLE_LENGTH 36000

// in this file we compute the Air Quality Index at a given time, to set an alarm if the AQI is > 200 ...


struct AQI_parameters {
    char date[32];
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

int Read_file(char * FileName, struct AQI_parameters * table, int longueur){
    char path[1024]; 
    snprintf(path,sizeof(path),"results/%s", FileName);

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
            int result = sscanf(buffer, "%[^,],%lf,%lf,%lf,%lf,%lf",
                table[count].date,
                &table[count].I_high,
                &table[count].I_low,
                &table[count].C_high,
                &table[count].C_low,
                &table[count].C);
            
                // writing the AQI value to the table if the line was read successfully
            if (result == 6) {
                table[count].AQI = AQI_calculator(
                    table[count].I_high,
                    table[count].I_low,
                    table[count].C_high,
                    table[count].C_low,
                    table[count].C
                );
            }
            count++;
        }
    fclose(file);
    return count;
};


int Read_line(char *line, struct AQI_parameters *parameters) {
    
    // Read one CSV line
    int result = scanf(line,"%[^,],%s,%lf,%lf,%lf,%lf,%lf",  
    parameters->date,
    &parameters->I_high,
    &parameters-> I_low,
    &parameters->C_high,
    &parameters->C_low,
    &parameters->C);
    return (result == 6);
}

int Write_file(char *FileName, struct AQI_parameters *table, int nbData) {

    FILE *file = fopen(FileName, "w");
    printf("FILE OPENED\n");
    if(file == NULL) {
        printf("Erreur lors de la creation du fichier\n");
        return -1;
    }

    // En-tête du fichier CSV
    fprintf(file, "date, AQI\n");

    for(int i = 0; i < nbData; i++) {
        printf("Writing data for date: %s, AQI: %.2f\n", table[i].date, table[i].AQI);
        // On ignore les valeurs manquantes

            fprintf(file, "%s,%.2f\n",
                    table[i].date,
                    table[i].AQI);
    }

    fclose(file);

    printf("Fichier %s cree avec succes !\n", FileName);

    return 1;
}

int main(){

    struct AQI_parameters *table_ARIMA = malloc(MAX_TABLE_LENGTH * sizeof(struct AQI_parameters));
    // calculate AQI for every hour in the model, and store the results in a CSV file
    int nb_data_arima =Read_file("AQI_parameters_ARIMA.csv", table_ARIMA, MAX_TABLE_LENGTH);

    for(int i = 0; i < nb_data_arima; i++){
        table_ARIMA[i].AQI = AQI_calculator(
            table_ARIMA[i].I_high,
            table_ARIMA[i].I_low, 
            table_ARIMA[i].C_high, 
            table_ARIMA[i].C_low, 
            table_ARIMA[i].C);
    }
    Write_file("results/AQI_ARIMA.csv", table_ARIMA, nb_data_arima);

    free(table_ARIMA);

    struct AQI_parameters *table_forest = malloc(MAX_TABLE_LENGTH * sizeof(struct AQI_parameters));

    int nb_data_forest = Read_file("AQI_parameters_forest.csv", table_forest, MAX_TABLE_LENGTH);



    for(int i = 0; i < nb_data_forest; i++){
        printf("ca marche !\n");
        table_forest[i].AQI = AQI_calculator(
            table_forest[i].I_high,
            table_forest[i].I_low, 
            table_forest[i].C_high, 
            table_forest[i].C_low, 
            table_forest[i].C);
    }

   
    Write_file("results/AQI_forest.csv", table_forest, nb_data_forest
    );

    free(table_forest);

    return 0;

}


