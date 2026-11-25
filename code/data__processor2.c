
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define MAX_TABLE_LENGTH 35100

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


struct Measurement {
    // Structure containing only the required data
    double Time;
    int Month;
    double PM25;
};

int ReadLine(char *line, struct Measurement *data) {
    
    // Read one CSV line
    int year, month, day, hour;

    data->Month = month;
    data->Time = ConvertTime(year, month, day, hour);

    return 1;
}

int ReadFile(char *filename, struct Measurement *table) {
    // Read CSV file

    printf("FICHIER OUVERT\n"); // test to verify the function works
    char path[1024];
    snprintf(path, sizeof(path), "data/%s", filename);

    FILE *file = fopen(path, "r");
    if (file == NULL) {
        printf("Error opening file\n");
        return -1;
    }

    char buffer[4096];
    int n = 0;

    fgets(buffer, sizeof(buffer), file); // Skip header

    while (fgets(buffer, sizeof(buffer), file) != NULL
           && n < MAX_TABLE_LENGTH) {

        if (ReadLine(buffer, &table[n]))
            n = n + 1;
    }

    fclose(file);
    return n;
};

int WriteFile(char *filename, struct Measurement *table, int nbData) {
    // Write output CSV
    FILE *file = fopen(filename, "w");

    if (file == NULL) {
        printf("Error creating file\n");
        return -1;
    }

    fprintf(file, "Time,Month,PM25\n");

    for (int i = 0; i < nbData; i++) {

        if (table[i].PM25 >= 0) {
            fprintf(file, "%.0f,%d,%.2f\n",
                    table[i].Time,
                    table[i].Month,
                    table[i].PM25);
        }
    }

    fclose(file);
}

int main() {
        printf("debut du programme\n");
    struct Measurement *table = malloc(MAX_TABLE_LENGTH * sizeof(struct Measurement));

    if (table == NULL)
        return 1;

    int nbData = ReadFile("Wanliu.csv", table);

    if (nbData >= 0) {
        printf("Number of measurements: %d\n", nbData);
        WriteFile("data/PM25.csv", table, nbData);
    }

    free(table);
    return 0;
}
