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

.data

FIB_SIZE = 50
arr_size: .word FIB_SIZE

.align 4
arr: .space FIB_SIZE * 4

str_prompt: .asciiz "Number of fibonnaci numbers: "
str_toolarge: .asciiz "number must be smaller than "
str_toosmall: .asciiz "number must be greater than or equal to two\n"
str_fib_prefix: .asciiz "0 1 "

newline: .asciiz "\n"

.text

# fib(n)
fib:

fib_i_init:
   move $t3, $a0
   mul $t3, $t3, 4
   

   li $t0, 0    # t0 = 0
   sw $t0, arr  # arr[0] = t0
   li $t0, 1    # t0 = 1
   sw $t0, arr+4 # arr[1] = t0

   li $t0, 8

   # manually output 
   li $v0, SYSCALL_PRINT_STRING
   la $a0, str_fib_prefix
   syscall
fib_i_cond:
   bge $t0, $t3, fib_i_false
fib_i_body:
   # fib(i) = fib(i-1) + fib(i-2)
   lw $t1, arr-4($t0)
   lw $t2, arr-8($t0)

   add $t1, $t2
   sw $t1, arr($t0)

   # print 
   move $a0, $t1
   li $v0, SYSCALL_PRINT_INT
   syscall
   li $v0, SYSCALL_PRINT_CHAR
   li $a0, ' '
   syscall

fib_i_step:
   add $t0, 4

   b fib_i_cond
fib_i_false:
fib__epi:
   jr $ra



main: 
   # fib(0) = 0, fib(1) = 1

   lw $t0, arr_size

prompt:

   li $v0, SYSCALL_PRINT_STRING
   la $a0, str_prompt
   syscall

   li $v0, SYSCALL_READ_INT
   syscall 

   move $a0, $v0 

   blt $a0, $t0, check_gt2

   li $v0, SYSCALL_PRINT_STRING
   la $a0, str_toolarge
   syscall 
   li $v0, SYSCALL_PRINT_INT
   move $a0, $t0
   syscall
   
   li $v0, SYSCALL_PRINT_STRING
   la $a0, newline 
   syscall 
   b prompt

check_gt2:
   bge $t0, 2, input_ok
   la $a0, str_toosmall
   li $v0, SYSCALL_PRINT_STRING
   syscall
   b prompt

input_ok:

   move $a0, $v0
   j fib

   li $v0, EXIT_SUCCESS
   jr $ra