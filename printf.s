SYSCALL_PRINT_INT = 1		# $a0 int
SYSCALL_PRINT_FLOAT = 2		# $f12 float
SYSCALL_PRINT_DOUBLE = 3 	# $f12 and $f13 double
SYSCALL_PRINT_STRING = 4	# $a0 char*
SYSCALL_PRINT_CHAR = 11		# $a0 char
SYSCALL_READ_INT = 5		# $v0 int
SYSCALL_READ_FLOAT = 6		# $f0 float
SYSCALL_READ_DOUBLE = 7 	# $f0 and $f1 double
SYSCALL_READ_STRING = 8		# $a0 char*, $a1 int size
SYSCALL_READ_CHAR   = 12	# $v0 char
SYSCALL_FILE_OPEN = 13		# $a0 char* filename, $a1 int flags, $a2 mode_t -> $v0 fd
SYSCALL_FILE_READ = 14		# $a0 fd, $a1 void*, $a2 int (bytes to read)
SYSCALL_FILE_WRITE = 15
SYSCALL_FILE_CLOSE = 16
SYSCALL_PROC_SBRK = 9
SYSCALL_PROC_EXIT = 10
SYSCALL_PROC_EXITCODE = 17

EXIT_SUCCESS = 0
EXIT_FAILURE = 1


MAIN_RETURN_ADDRESS = 0x8000000c


.text

# print format string. supports %d %s
# it will print %d directly, whereas %s interpreted as memory addresses

# Args:
#   $a0     char*   format string
#   $a1     void    arg1
#   $a2     void    arg2
#   $a3     void    arg3

printf:
        sw $a1, printf_args+0
        sw $a2, printf_args+4
        sw $a3, printf_args+8

        move $t0, $a0   # ptr
        li $t3, 0       # argi

printf_loop_cond:
        lb $t1, 0($t0) # *ptr

        beqz $t1, printf_loop_end

printf_loop_body:
        lb $t2, 1($t0) # *(ptr+1)

        bne $t1, '%', printf_loop_body_putchar

        beq $t2, 'd', printf_loop_body_decimal
        beq $t2, 's', printf_loop_body_string

printf_loop_body_putchar:
        li $v0, SYSCALL_PRINT_CHAR
        move $a0, $t1
        syscall
        b printf_loop_step

printf_loop_body_decimal:
        li $v0, SYSCALL_PRINT_INT
        lw $a0, printf_args($t3)
        syscall
        addi $t0, $t0, 1         # ++ptr (consume formatchar)
        b printf_loop_body_wasformat

printf_loop_body_string:
        li $v0, SYSCALL_PRINT_STRING
        lw $a0, printf_args($t3)
        syscall
        addi $t0, $t0, 1         # ++ptr (consume formatchar)
        b printf_loop_body_wasformat

printf_loop_body_wasformat:
        addi $t3, $t3, 4         # ++argi

printf_loop_step:
        addi $t0, $t0, 1    	# ++ptr (consume %)
        b printf_loop_cond

printf_loop_end:
printf_epi:
        li $v0, 0
        jr $ra 


main:
        la $a0, str
        li $a1, name
        li $a2, 69
        jal printf
	

main_epi:
        li $v0, SYSCALL_PROC_EXITCODE
	li $a0, EXIT_SUCCESS
	syscall
#	li $ra, MAIN_RETURN_ADDRESS
#	jr $ra


.data

return_address:
        .word 0x8000000c
printf_args:
        .align 2
        .word 0,0,0

str:
	.asciiz "My name is %s and my age is %d\n"

name:
        .asciiz "jeff"

newline: 
	.asciiz "\n"
