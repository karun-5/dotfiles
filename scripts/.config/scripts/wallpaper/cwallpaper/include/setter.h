#ifndef SETTER_H
#define SETTER_H
#include <sys/types.h>  // for pid_t
#include <unistd.h>     // for fork(), execvp(), _exit()
#include <stdio.h>      // for perror()
#include <stddef.h>     // for NULL
int set_wallpaper(const char *path);

#endif
