#include "setter.h"
#include <stdio.h>
#include <stdlib.h>

int set_wallpaper(const char *path)
{

  
    if (!path)
        return -1;

    // Debug print
    printf("Setting wallpaper: %s\n", path);

    // Build the command safely
    // will be replaced by the execve and a monitor of about 5seconds will be added and the fork will be killed.
    // that way the control will be clear, and less resource will be utilised.
    char cmd[1024];
    snprintf(cmd, sizeof(cmd),
             "awww img \"%s\" --transition-type random",
             path);

    // Execute the command
    int ret = system(cmd);
    if (ret != 0)
    {
        perror("system failed");
        return -1;
    }

    return 0;
}
