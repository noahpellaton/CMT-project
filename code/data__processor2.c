
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#define MAX_TABLE_LENGTH 35100

// Convert date into hours since March 1, 2013
double ConvertTime(int year, int month, int day, int hour) {
    struct tm date = {0};
    date.tm_year = year - 1900;
    date.tm_mon = month - 1;
    date.tm_mday = day;
    date.tm_hour = hour;
    date.tm_isdst = -1;

    time_t t = mktime(&date);

    struct tm start = {0};
    start.tm_year = 2013 - 1900;
    start.tm_mon = 2;
    start.tm_mday = 1;
    start.tm_isdst = -1;

    return difftime(t, mktime(&start)) / 3600.0;
}

// Structure containing only the required data
struct Measurement {
    double Time;
    int Month;
    double PM25;
};

// Read one CSV line
int ReadLine(char *line, struct Measurement *data) {
    int year, month, day, hour;

    if (sscanf(line, "%*[^,],%d,%d,%d,%d,%lf",
               &year, &month, &day, &hour, &data->PM25) != 5)
        return 0;

    data->Month = month;
    data->Time = ConvertTime(year, month, day, hour);

    return 1;
}

// Read CSV file
int ReadFile(char *filename, struct Measurement *table) {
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
            n++;
    }

    fclose(file);
    return n;
}

// Write output CSV
void WriteFile(char *filename, struct Measurement *table, int n) {
    FILE *file = fopen(filename, "w");

    if (file == NULL) {
        printf("Error creating file\n");
        return;
    }

    fprintf(file, "Time,Month,PM25\n");

    for (int i = 0; i < n; i++) {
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
    struct Measurement *table =
        malloc(MAX_TABLE_LENGTH * sizeof(struct Measurement));

    if (table == NULL)
        return 1;

    int n = ReadFile("Wanliu.csv", table);

    if (n >= 0) {
        printf("Number of measurements: %d\n", n);
        WriteFile("data/PM25.csv", table, n);
    }

    free(table);
    return 0;
}
