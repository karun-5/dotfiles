#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <json-c/json.h>

#define BUF 8192

char socket_path[512];
char event_socket_path[512];

char last_output[BUF] = {0};

int connect_socket(const char *path) {
    int sock = socket(AF_UNIX, SOCK_STREAM, 0);
    if (sock < 0) {
        perror("socket");
        exit(1);
    }

    struct sockaddr_un addr;
    memset(&addr, 0, sizeof(addr));
    addr.sun_family = AF_UNIX;
    strncpy(addr.sun_path, path, sizeof(addr.sun_path) - 1);

    if (connect(sock, (struct sockaddr*)&addr, sizeof(addr)) < 0) {
        perror("connect");
        close(sock);
        exit(1);
    }

    return sock;
}

char* hyprctl(const char *cmd) {
    int sock = connect_socket(socket_path);

    write(sock, cmd, strlen(cmd));

    char *buffer = malloc(BUF);
    if (!buffer) {
        perror("malloc");
        exit(1);
    }

    int len = read(sock, buffer, BUF - 1);
    if (len < 0) {
        perror("read");
        close(sock);
        free(buffer);
        exit(1);
    }

    buffer[len] = '\0';

    close(sock);
    return buffer;
}

void reduce_name(char *dest, const char *src, size_t max_len) {
    size_t len = strlen(src);

    if (len <= max_len) {
        strcpy(dest, src);
    } else {
        strncpy(dest, src, max_len - 1);
        dest[max_len - 1] = '\0';
        strcat(dest, "…");
    }
}

void reduce_name_end(char *dest, const char *src, size_t max_len) {
    size_t len = strlen(src);

    if (len <= max_len) {
        strcpy(dest, src);
    } else {
        const char *start = src + (len - (max_len - 1));
        snprintf(dest, max_len + 1, "…%s", start);
    }
}

void print_tabs() {
    char *clients_json = hyprctl("j/clients");
    char *ws_json = hyprctl("j/activeworkspace");
    char *aw_json = hyprctl("j/activewindow");

    struct json_object *clients = json_tokener_parse(clients_json);
    struct json_object *ws = json_tokener_parse(ws_json);
    struct json_object *aw = json_tokener_parse(aw_json);

    if (!clients || !ws || !aw) {
        goto cleanup;
    }

    int ws_id = json_object_get_int(
        json_object_object_get(ws, "id")
    );

    const char *active_addr =
        json_object_get_string(
            json_object_object_get(aw, "address")
        );

    int len = json_object_array_length(clients);

    char output[BUF] = {0};
    char temp[512];

    for (int i = 0; i < len; i++) {
        struct json_object *client =
            json_object_array_get_idx(clients, i);

        struct json_object *workspace =
            json_object_object_get(client, "workspace");

        int cid = json_object_get_int(
            json_object_object_get(workspace, "id")
        );

        if (cid != ws_id) continue;

        const char *title =
            json_object_get_string(
                json_object_object_get(client, "title")
            );

        const char *addr =
            json_object_get_string(
                json_object_object_get(client, "address")
            );

        const char *class =
          json_object_get_string(
              json_object_object_get(client, "class")
          );
        int use_reverse = 0;

        if (strstr(title, "/") || strstr(title, "~") ||
            (class && (
                strstr(class, "kitty") ||
                strstr(class, "alacritty") ||
                strstr(class, "wezterm")
            ))
            ) {
            use_reverse = 1;
        }

        char reduced[21] = {0};
        if (!title || strlen(title) == 0)
            reduced[0] = '~';
        else
        {
          if(use_reverse)
            reduce_name_end(reduced, title, 15);
          else
            reduce_name(reduced, title, 15);
        }

        /*
        if (strcmp(addr, active_addr) == 0) {
            snprintf(temp, sizeof(temp),
                "<span foreground=\"#89b4fa\" weight=\"bold\">%s</span>  ",
                reduced);
        } else {
            snprintf(temp, sizeof(temp), "%s ", reduced);
        }
        */
        if (strcmp(addr, active_addr) == 0) {
            snprintf(temp, sizeof(temp),
                "<span foreground=\"#7aa2f7\"> </span>"
                "<span foreground=\"#89b4fa\" weight=\"bold\">%s</span>",
                reduced);
        } else {
            snprintf(temp, sizeof(temp),
                "<span foreground=\"#6c7086\"> </span>"
                "<span foreground=\"#cdd6f4\">%s</span>",
                reduced);
        }

        strncat(output, temp, sizeof(output) - strlen(output) - 1);
    }

    // Only print if changed
    if (strcmp(output, last_output) != 0) {
        printf("%s\n", output);
        fflush(stdout);
        strncpy(last_output, output, sizeof(last_output) - 1);
    }

cleanup:
    free(clients_json);
    free(ws_json);
    free(aw_json);

    if (clients) json_object_put(clients);
    if (ws) json_object_put(ws);
    if (aw) json_object_put(aw);
}

int main() {
    char *runtime = getenv("XDG_RUNTIME_DIR");
    char *sig = getenv("HYPRLAND_INSTANCE_SIGNATURE");

    if (!runtime || !sig) {
        fprintf(stderr, "Hyprland environment not found\n");
        return 1;
    }

    snprintf(socket_path, sizeof(socket_path),
        "%s/hypr/%s/.socket.sock", runtime, sig);

    snprintf(event_socket_path, sizeof(event_socket_path),
        "%s/hypr/%s/.socket2.sock", runtime, sig);

    int event_sock = connect_socket(event_socket_path);

    char buffer[1024];
    int n;

    // Initial draw
    print_tabs();

    while ((n = read(event_sock, buffer, sizeof(buffer) - 1)) > 0) {
        buffer[n] = '\0';

        if (strstr(buffer, "openwindow") ||
            strstr(buffer, "closewindow") ||
            strstr(buffer, "workspace") ||
            strstr(buffer, "activewindow") ||
            strstr(buffer, "movewindow")) {

            usleep(50000); // debounce (50ms)
            print_tabs();
        }
    }

    close(event_sock);
    return 0;
}
