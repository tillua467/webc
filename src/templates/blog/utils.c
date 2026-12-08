#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <dirent.h>
#include <sys/stat.h> // for stat() and S_ISREG

#ifdef _WIN32
static char *strndup(const char *s, size_t n) { // windows don't have it
    size_t len = strlen(s);
    if (len > n)
        len = n;
    char *copy = (char *)malloc(len + 1);
    if (copy) {
        memcpy(copy, s, len);
        copy[len] = '\0';
    }
    return copy;
}

static int is_regular_file(const char *dir_path, const char *file_name) {
    struct stat st;
    char *full_path = malloc(snprintf(NULL, 0, "%s/%s", dir_path, file_name) + 1);
    snprintf(full_path, sizeof(full_path), "%s/%s", dir_path, file_name);
    if (stat(full_path, &st) == 0){
        free(full_path);
        return S_ISREG(st.st_mode);
    }
    free(full_path);
    return 0;
}
#endif

static const char *get_file_extension(const char *file_name) {
    const char *dot = strrchr(file_name, '.');
    if(!dot || dot == file_name) {
        return "";
    }
    return dot + 1;
}

static int count_md_files_in_directory(const char *path) {
    DIR *dir;
    struct dirent *entry;
    int file_count = 0;

    dir = opendir(path);
    if (dir == NULL) {
        perror("opendir");
        return -1; // Return -1 to indicate an error
    }

    while ((entry = readdir(dir)) != NULL) {
        if (is_regular_file(path, entry->d_name) && strcmp(get_file_extension(entry->d_name), "md") == 0){
            file_count++;
        }
    }

    closedir(dir);

    return file_count;
}

static char** listMarkdownFiles(const char *dir_path, int *num_files) {
    DIR *dir;
    struct dirent *entry;
    char **markdown_files = NULL;
    int count = 0;

    dir = opendir(dir_path);
    if (dir == NULL) {
        perror("Error opening directory");
        return NULL;
    }

    while ((entry = readdir(dir)) != NULL) {
        if (is_regular_file(dir_path, entry->d_name)) { // Check if it is a regular file
            const char *file_name = entry->d_name;
            const char *file_extension = strrchr(file_name, '.');
            if (file_extension != NULL && strcmp(file_extension, ".md") == 0) {
                markdown_files = (char**)realloc(markdown_files, (count + 1) * sizeof(char*));
                markdown_files[count] = (char*)malloc(strlen(dir_path) + strlen(file_name) + 2); // +2 for '/' and '\0'
                sprintf(markdown_files[count], "%s/%s", dir_path, file_name);
                count++;
            }
        }
    }

    closedir(dir);

    *num_files = count;
    return markdown_files;
}

static const char *get_filename_without_extension(const char *path) {
    const char *filename = strrchr(path, '/');
    if (!filename) {
        filename = strrchr(path, '\\');
    }
    
    if (filename) {
        const char *dot = strrchr(filename, '.');
        if (dot) {
            return strndup(filename + 1, dot - filename - 1);
        } else {
            return filename + 1;
        }
    } else {
        return path;
    }
}

static void replaceUnderscoresAndCapitalize(char *str) {
    int capitalizeNext = 1;
    while (*str) {
        if (*str == '_' || *str == '-') {
            *str = ' ';
            capitalizeNext = 1;
        } else if (capitalizeNext && isalpha(*str)) {
            *str = toupper(*str);
            capitalizeNext = 0;
        } else {
            *str = tolower(*str);
        }
        str++;
    }
}
