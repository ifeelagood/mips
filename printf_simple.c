#include <stdio.h>
#include <stdarg.h>
#include <string.h>
#include <stdlib.h>
#include <math.h>


void myprintf(const char* fmt, void* args[4]) {
    int argi = 0;

    const char* ptr = fmt;

    printf_loop_cond:
    if (ptr == NULL || *ptr == '\0') goto printf_loop_end;
    
    printf_loop_body:
    char a = *ptr;
    char b = *(ptr+1);

    if (a != '%') goto printf_loop_notformat;
    
    if (b == 'd') goto printf_loop_body_decimal;
    if (b == 's') goto printf_loop_body_string;
    if (b == 'f') goto printf_loop_body_float;

    printf_loop_notformat:
    putc(a, stdout);
    goto printf_loop_step;

    printf_loop_body_decimal:
    fprintf(stdout, "%d", *(int*)args[argi]);
    goto printf_loop_body_wasformat;

    printf_loop_body_string:
    fprintf(stdout, "%s", (const char*)args[argi]);
    goto printf_loop_body_wasformat;

    printf_loop_body_float:
    fprintf(stdout, "%f", *(float*)args[argi]);
    goto printf_loop_body_wasformat;
    
    printf_loop_body_wasformat:
    ++ptr;
    ++argi;

    printf_loop_step:
    ++ptr;  // consume %
    goto printf_loop_cond;
    
    printf_loop_end:
    return;
}


int main (){
    void* args[4];
    
    int arg1 = 42;
    char str[] = "daniel";
    float fp = 420.69;
    args[0] = &arg1;
    args[1] = &str;
    args[2] = &fp;

    myprintf("% % % hello number %d and person %s and float %f !\n", (void**)args);
}