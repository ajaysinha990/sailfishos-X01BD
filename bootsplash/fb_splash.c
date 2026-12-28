// Copyright (c) 2026 Ajay Sinha
// SPDX-License-Identifier: MIT

#define _GNU_SOURCE
#include <dirent.h>
#include <fcntl.h>
#include <linux/fb.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <sys/prctl.h>
#include <unistd.h>
#include <zlib.h>

static int proc_exists(const char *target) {
    DIR *d = opendir("/proc");
    if (!d)
        return 0;
    struct dirent *de;
    char path[128], buf[64];
    int found = 0;
    while ((de = readdir(d)) != NULL) {
        if (de->d_name[0] < '0' || de->d_name[0] > '9')
            continue;
        snprintf(path, sizeof(path), "/proc/%s/comm", de->d_name);
        int pfd = open(path, O_RDONLY);
        if (pfd < 0)
            continue;
        ssize_t n = read(pfd, buf, sizeof(buf) - 1);
        close(pfd);
        if (n > 0) {
            buf[n] = '\0';
            char *nl = strchr(buf, '\n');
            if (nl)
                *nl = '\0';
            if (strcmp(buf, target) == 0) {
                found = 1;
                break;
            }
        }
    }
    closedir(d);
    return found;
}

int main(int argc, char **argv) {
    const char *splash_path = (argc > 1) ? argv[1] : "/bootsplash.gz";

    int fd = open("/dev/fb0", O_RDWR);
    if (fd < 0)
        fd = open("/dev/graphics/fb0", O_RDWR);
    if (fd < 0)
        return 1;

    struct fb_var_screeninfo vi;
    struct fb_fix_screeninfo fi;
    if (ioctl(fd, FBIOGET_VSCREENINFO, &vi) < 0 ||
        ioctl(fd, FBIOGET_FSCREENINFO, &fi) < 0) {
        close(fd);
        return 1;
    }

    ioctl(fd, FBIOBLANK, FB_BLANK_UNBLANK);

    if (fi.smem_len == 0 || vi.xres == 0 || vi.yres == 0) {
        close(fd);
        return 1;
    }

    uint8_t *fb = mmap(NULL, fi.smem_len, PROT_READ | PROT_WRITE, MAP_SHARED, fd, 0);
    if (fb == MAP_FAILED) {
        close(fd);
        return 1;
    }

    memset(fb, 0, fi.smem_len);

    gzFile gz = gzopen(splash_path, "rb");
    if (gz) {
        uint32_t bpp = vi.bits_per_pixel / 8;
        if (bpp == 0)
            bpp = 4;
        uint32_t row_bytes = vi.xres * bpp;
        if (row_bytes > fi.line_length)
            row_bytes = fi.line_length;
        for (uint32_t y = 0; y < vi.yres; y++) {
            uint32_t off = y * fi.line_length;
            if (off + row_bytes > fi.smem_len)
                break;
            int got = 0;
            while (got < (int)row_bytes) {
                int r = gzread(gz, fb + off + got, row_bytes - got);
                if (r <= 0)
                    break;
                got += r;
            }
            if (got < (int)row_bytes)
                break;
        }
        gzclose(gz);
    }

    vi.xoffset = 0;
    vi.yoffset = 0;
    vi.activate = FB_ACTIVATE_NOW | FB_ACTIVATE_FORCE;
    ioctl(fd, FBIOPAN_DISPLAY, &vi);

    munmap(fb, fi.smem_len);

    pid_t pid = fork();
    if (pid < 0) {
        close(fd);
        return 1;
    }
    if (pid > 0) {
        /* Parent returns immediately so initrd boot proceeds without delay */
        return 0;
    }

    setsid();
    prctl(PR_SET_NAME, "@bootsplash", 0, 0, 0);
    if (argc > 0 && argv[0]) {
        size_t l = strlen(argv[0]);
        memset(argv[0], 0, l);
        snprintf(argv[0], l + 1, "@bootsplash");
    }

    int devnull = open("/dev/null", O_RDWR);
    if (devnull >= 0) {
        dup2(devnull, 0);
        dup2(devnull, 1);
        dup2(devnull, 2);
        if (devnull > 2)
            close(devnull);
    }

    /* Hold /dev/fb0 open so mdss_fb doesn't blank on close until UI is up */
    for (int i = 0; i < 80; i++) {
        usleep(500000);
        if (proc_exists("lipstick") && (proc_exists("composer@2.1-se") || proc_exists("mce"))) {
            sleep(4);
            break;
        }
    }

    close(fd);
    return 0;
}
