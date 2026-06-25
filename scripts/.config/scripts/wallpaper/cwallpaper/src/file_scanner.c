#define _POSIX_C_SOURCE 200809L

#include "file_scanner.h"
#include <dirent.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define INITIAL_CAPACITY 32

// check if file has valid image extension
static int is_image_file(const char *name) {
  const char *ext = strrchr(name, '.');
  if (!ext)
    return 0;

  ext++; // skip '.'

  return strcmp(ext, "jpg") == 0 || strcmp(ext, "jpeg") == 0 ||
         strcmp(ext, "png") == 0 || strcmp(ext, "gif") == 0;
}

int scan_directory(WallpaperList *list) {
  if (!list || !list->base) {
    printf("no list, or base directory\n");
    return -1;
  }

  DIR *dir = opendir(list->base);
  if (!dir) {
    printf("was not able to open the directory.\n");
    return -1;
  }

  struct dirent *entry;

  size_t capacity = INITIAL_CAPACITY;
  size_t count = 0;

  char **items = malloc(capacity * sizeof(char *));
  if (!items) {
    closedir(dir);
    return -1;
  }

  while ((entry = readdir(dir)) != NULL) {
    // skip . and ..
    if (strcmp(entry->d_name, ".") == 0 || strcmp(entry->d_name, "..") == 0)
      continue;

    if (!is_image_file(entry->d_name))
      continue;

    // grow array if needed
    if (count >= capacity) {
      capacity += INITIAL_CAPACITY;
      char **tmp = realloc(items, capacity * sizeof(char *));
      if (!tmp) {
        closedir(dir);
        return -1;
      }
      items = tmp;
    }

    items[count++] = strdup(entry->d_name);
  }

  closedir(dir);

  // free old list (important!)
  // for now we are freeing in the v1 we will make it a global shared state
  // where the free will be taken care outside.
  reset_wallpaper_list(list);

  list->items = items;
  list->count = count;

  return 0;
}

void reset_wallpaper_list(WallpaperList *list) {
  for (size_t i = 0; i < list->count; i++)
    free(list->items[i]);
  free(list->items);
  list->items = NULL;
  list->count = 0;
}
