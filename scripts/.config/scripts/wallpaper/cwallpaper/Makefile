# Compiler
CC = gcc

# Compiler flags
CFLAGS = -Wall -Wextra -std=c11 -Iinclude

# Source files
SRCS = src/main.c src/file_scanner.c src/selector.c src/setter.c

# Object files in build folder
OBJS = $(patsubst src/%.c,build/%.o,$(SRCS))

# Output binary
TARGET = wallpaper_changer

# Default rule
all: $(TARGET)

# Link object files
$(TARGET): $(OBJS)
	$(CC) $(CFLAGS) -o $@ $(OBJS)

# Compile .c to .o in build/
build/%.o: src/%.c | build
	$(CC) $(CFLAGS) -c $< -o $@

# Create build directory if it doesn't exist
build:
	mkdir -p build

# Clean
clean:
	rm -rf build $(TARGET)

# Rebuild
rebuild: clean all

.PHONY: all clean rebuild
