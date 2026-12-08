CC = cc

CFLAGS = -Wall -ggdb -fPIC -Iinclude -O0 -g3 -DDEBUG

ifeq ($(OS),Windows_NT)
    CFLAGS += -DWINDOWS
	LDFLAGS = -Llib/ -lcmark -lws2_32 -lpthread
else
	LDFLAGS = -Llib/ -lcmark
endif

SRC_DIR = src
INCLUDE_DIR = include
BUILD_DIR = build
OBJECTS_DIR = $(BUILD_DIR)/objects
INSTALL_DIR = /usr/lib

ifeq ($(OS),Windows_NT)
    INSTALL_DIR = C:\Program Files\webc\lib
    INCLUDE_INSTALL_DIR = C:\Program Files\webc\include
	TARGETS = static dll
    INSTALL = install_windows
else
    INSTALL_DIR = /usr/lib/
    INCLUDE_INSTALL_DIR = /usr/local/include/webc
	TARGETS = shared static
    INSTALL = install_unix
endif

SRC = $(wildcard $(SRC_DIR)/*.c) \
      $(wildcard $(SRC_DIR)/actions/*.c) \
      $(wildcard $(SRC_DIR)/core/*.c) \
      $(wildcard $(SRC_DIR)/md/*.c) \
      $(wildcard $(SRC_DIR)/server/*.c) \
      $(wildcard $(SRC_DIR)/templates/*.c) \
      $(wildcard $(SRC_DIR)/templates/blog/*.c) \
      $(wildcard $(SRC_DIR)/templates/markdown/*.c) \
      $(wildcard $(SRC_DIR)/templates/pss/*.c) \
      $(wildcard $(SRC_DIR)/templates/spp/*.c) \
      $(wildcard $(SRC_DIR)/ui/*.c) \
      $(wildcard $(SRC_DIR)/ui/daisy/*.c)
OBJ = $(patsubst $(SRC_DIR)/%.c,$(OBJECTS_DIR)/%.o,$(SRC))
OBJ_FILES = $(OBJ)
OUTPUT_DIR = $(BUILD_DIR)/output
LIB_NAME = $(OUTPUT_DIR)/libwebc.so
STATIC_LIB_NAME = $(OUTPUT_DIR)/libwebc.a
DLL_NAME = $(OUTPUT_DIR)/webc.dll

all: $(TARGETS)

ifeq ($(OS),Windows_NT)
$(OUTPUT_DIR):
	-mkdir $(subst /,\,$(OUTPUT_DIR))

$(OBJECTS_DIR)/%.o: $(SRC_DIR)/%.c
	-mkdir $(subst /,\,$(dir $@))
	$(CC) $(CFLAGS) -c -o $@ $<
else
$(OUTPUT_DIR):
	mkdir -p $(OUTPUT_DIR)

$(OBJECTS_DIR)/%.o: $(SRC_DIR)/%.c
	mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -c -o $@ $<
endif

shared: $(BUILD_DIR) $(OBJ_FILES)
	$(CC) -shared -o $(LIB_NAME) $(OBJ_FILES) $(LDFLAGS)
	chmod 755 $(LIB_NAME)

static: $(BUILD_DIR) $(OBJ_FILES)
	ar rcs $(STATIC_LIB_NAME) $(OBJ_FILES)
	chmod 644 $(STATIC_LIB_NAME)

dll: $(BUILD_DIR) $(OBJ_FILES)
	$(CC) -shared -o $(DLL_NAME) $(OBJ_FILES) -Wl,--out-implib,$(BUILD_DIR)/output/libwebc.dll.a $(LDFLAGS)
	chmod 644 $(DLL_NAME)
	chmod 644 $(BUILD_DIR)/output/libwebc.dll.a

install: all
	make $(INSTALL)

install_unix:
	# Install shared library
	sudo mkdir -p $(INSTALL_DIR)
	sudo cp $(LIB_NAME) $(INSTALL_DIR)
	sudo chmod 755 $(INSTALL_DIR)/libwebc.so
	
	# Install static library
	sudo cp $(STATIC_LIB_NAME) $(INSTALL_DIR)
	sudo chmod 644 $(INSTALL_DIR)/libwebc.a
	
	# Install header files
	sudo rm -rf $(INCLUDE_INSTALL_DIR)
	sudo mkdir -p $(INCLUDE_INSTALL_DIR)
	sudo cp -r $(INCLUDE_DIR)/* $(INCLUDE_INSTALL_DIR)
	sudo chmod 644 $(INCLUDE_INSTALL_DIR)/*.h

install_windows:
	# TODO
	# Install DLL and import library (Windows specific)
	-mkdir $(INSTALL_DIR)
	cp $(DLL_NAME) $(INSTALL_DIR)
	cp $(BUILD_DIR)/output/libwebc.dll.a $(INSTALL_DIR)
	chmod 644 $(INSTALL_DIR)/webc.dll
	chmod 644 $(INSTALL_DIR)/libwebc.dll.a

ifeq ($(OS),Windows_NT)
	-rmdir /s /q $(BUILD_DIR)
else
clean:
	rm -rf $(BUILD_DIR)
endif

compile_commands.json: $(SRC_FILES)
	bear -- make

.PHONY: all clean shared static dll install install_unix install_windows

