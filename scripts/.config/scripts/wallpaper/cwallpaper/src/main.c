#define _POSIX_C_SOURCE 200809L
#include "../include/config.h"
#include "../include/selector.h"
#include "../include/setter.h"
#include "file_scanner.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

// Default fallback directory used when no config file is found.
// Resolved relative to $HOME so the binary is portable across users.
static const char *default_dir_suffix = "/Pictures/wallpapers";
char *prv_img = NULL;

int main() {
  // Try to load the user-provided config first.
  // Config cfg;
  const char *cfg_path = getenv("CWALLPAPER_CONFIG");
  if (!cfg_path)
    cfg_path = "config/default.conf";

  char resolved_dir[MAX_PATH];
  /* if (load_config(cfg_path, &cfg) == 0 && cfg.directory[0] != '\0') {
     snprintf(resolved_dir, sizeof(resolved_dir), "%s", cfg.directory);
   } else
   */
  {
    const char *home = getenv("HOME");
    if (!home)
      home = "/tmp";
    snprintf(resolved_dir, sizeof(resolved_dir), "%s%s", home,
             default_dir_suffix);
  }

  WallpaperList *list = malloc(sizeof(WallpaperList));
  if (!list) {
    printf("failed to allocate memory for the wallpaper list.\n");
    return -1;
  }
  list->base = strdup(resolved_dir);

  int wrong_scan = 0;
  while (1) {
    // we would be replacing most of this with a thread and have it run
    // parallely and have the loop sleep flow properly without interrupt.

    printf("Running the while loop.\n\n");
    // scan directory.
    if (scan_directory(list) != 0) {
      printf("got the wrong scan :%d\n", wrong_scan);
      if (wrong_scan == 5)
        break;
      wrong_scan++;
      continue;
    }
    wrong_scan = 0;

    // select a random image from the list.
    char *img_path = select_random(list);
    while (prv_img && list->count > 1 && strcmp(img_path, prv_img) == 0)
      img_path = select_random(list);
    if (prv_img)
      free(prv_img);
    prv_img = strdup(img_path);

    // set the selected image as the wallpaper.
    set_wallpaper(img_path);
    free(img_path);

    sleep(283);
  }
  if (prv_img)
    free(prv_img);
  reset_wallpaper_list(list);
  free(list);
  printf("The program is terminated.\n");
  return 0;
}
