#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>
#include <dlfcn.h>
int __isoc23_sscanf(const char *s, const char *f, ...) {
    static int (*real_vsscanf)(const char *, const char *, va_list);
    if (!real_vsscanf) real_vsscanf = (int (*)(const char *, const char *, va_list))dlsym(RTLD_NEXT, "vsscanf");
    va_list ap; va_start(ap, f);
    int r = real_vsscanf(s, f, ap);
    va_end(ap); return r;
}
long __isoc23_strtol(const char *s, char **e, int b) {
    static long (*real_strtol)(const char *, char **, int);
    if (!real_strtol) real_strtol = (long (*)(const char *, char **, int))dlsym(RTLD_NEXT, "strtol");
    return real_strtol(s, e, b);
}
unsigned long __isoc23_strtoul(const char *s, char **e, int b) {
    static unsigned long (*real_strtoul)(const char *, char **, int);
    if (!real_strtoul) real_strtoul = (unsigned long (*)(const char *, char **, int))dlsym(RTLD_NEXT, "strtoul");
    return real_strtoul(s, e, b);
}
double sr2_fmod_compat(double x, double y) {
    static double (*real_fmod)(double, double);
    if (!real_fmod) real_fmod = (double (*)(double, double))dlsym(RTLD_NEXT, "fmod");
    return real_fmod(x, y);
}
double fmod(double x, double y) { return sr2_fmod_compat(x, y); }
