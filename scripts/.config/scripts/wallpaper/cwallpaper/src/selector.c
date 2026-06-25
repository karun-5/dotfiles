#include "selector.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

char *select_random(WallpaperList *list) {
  if (!list || list->count == 0)
    return NULL;

  static int seeded = 0;
  if (!seeded) {
    srand(time(NULL));
    seeded = 1;
  }

  size_t index = ((rand() % 37) * rand() / rand() + rand()) % list->count;

  char *img_path = list->items[index];

  size_t len = strlen(list->base) + strlen(img_path) + 2;
  char *full_path = malloc(len);
  if (!full_path)
    return NULL;

  snprintf(full_path, len, "%s/%s", list->base, img_path);

  return full_path;
}
