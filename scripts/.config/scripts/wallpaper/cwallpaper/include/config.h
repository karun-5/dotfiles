#ifndef CONFIG_H
#define CONFIG_H

#define MAX_PATH 1024

typedef struct {
    char directory[MAX_PATH];
    int interval; // seconds
} Config;

int load_config(const char *path, Config *config);

#endif
