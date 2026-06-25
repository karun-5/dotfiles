#ifndef FILE_SCANNER_H
#define FILE_SCANNER_H

#include <stddef.h>

typedef struct {
  char *base;
  char **items;
  size_t count;
} WallpaperList;

int scan_directory(WallpaperList *list);
void reset_wallpaper_list(WallpaperList *list);

/*
 * need to make this such that it will take the input of config.
 * so that we can just add teh config to the scanner.
 * which will take care fo the inteligent inner file scanning.
 * which is currently missing.
 */

#endif
