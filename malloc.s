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
SYSCALL_PROC_SBRK = 9
SYSCALL_PROC_EXIT = 10
SYSCALL_PROC_EXITCODE = 17

EXIT_SUCCESS = 0
EXIT_FAILURE = 1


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

# strlen: get length of string (excluding null terminator)
# Args:
#	$a0	char*	string
# Returns:
#	$v0	int	size
strlen:
	move $t0, $a0
	move $t1, $a0

strlen_loop_cond:
	lb $t2, 0($t1)
	beqz $t2, strlen_loop_end
strlen_loop_step:
	addi $t1, $t1, 1
	b strlen_loop_cond
strlen_loop_end:
	sub $v0, $t1, $t0
strlen_epi:
	jr $ra

# strcpy: copy src into dest
# Args:
#	$a0	char*	dest
#	$a1	char*	src
strcpy:
	move $t0, $a0
	move $t1, $a1

strcpy_loop_cond:
	lb $t2, 0($t1)

	beqz $t2, strcpy_loop_end # if (*src == '\0') return

	sb $t2, 0($t0)

strcpy_loop_step:
	addi $t0, $t0, 1
	addi $t1, $t1, 1
	b strcpy_loop_cond
strcpy_loop_end:
strcpy_epi:
	jr $ra 


# malloc: allocate memory using sbrk (extend data segment)
# its really calloc in disguise
# Args:
# 	$a0 number of bytes to allocate
# 	$a1 alignment
# Returns:
# 	$v0 start address
malloc:
	move $t0, $a0   # n
	move $t1, $a1   # alignment

	lw $t2, heap_end_addr

	# addr - addr % alignment + alignment if addr % alignment != 0
	rem $t3, $t2, $t1 

	move $t6, $t0	# n' = n
	move $t5, $t2   # start_addr = heap_end_adr

	beqz $t3, malloc_start_addr_aligned

	sub $t4, $t1, $t3 # temp = alignment - addr % alignment
	add $t5, $t2, $t4 # start_addr = addr + temp

	add $t6, $t0, $t4 # n' = n + temp ( allocate more )

malloc_start_addr_aligned:
	li $v0, SYSCALL_PROC_SBRK
	move $a0, $t6
	syscall

	# update heap end addr
	add $t7, $t2, $t6 # end_addr = heap_addr + n'
	sw $t7, heap_end_addr

	# zero all memory
malloc_loop_init:
	move $t7, $t5
	lw $t8, heap_end_addr
malloc_loop_cond:
	bgt $t7, $t8, malloc_loop_end
malloc_loop_body:
	sb $0, 0($t7) # *ptr = 0
malloc_loop_step:
	addi $t7, 1
	b malloc_loop_cond
malloc_loop_end:
malloc_epi:
	move $v0, $t5

	jr $ra

main: 
	# store heap end address, required for malloc
	la $t0, heap_begin
	sw $t0, heap_end_addr

	# prompt for string
	li $v0, SYSCALL_READ_STRING
	la $a0, readline_buffer
	li $a1, READLINE_BUFFER_SIZE
	syscall

	# show address of static buffer
	la $a0, addr1str
	la $a1, readline_buffer
	jal printf

	la $a0, readline_buffer
	jal strlen

	move $s0, $v0 

	move $a0, $v0   # sizeof string
	li $a1, 1	# 1 byte alignment
	jal malloc

	move $s1, $v0 # string pointer
	
	move $a0, $s1 		# dest
	la $a1, readline_buffer # src
	jal strcpy

	# show address of dynamic buffer
	la $a0, addr2str
	move $a1, $s1
	jal printf

	li $v0, SYSCALL_PRINT_STRING
	move $a0, $s1 
	syscall

main_epi:
	li $v0, SYSCALL_PROC_EXITCODE
	li $a0, EXIT_SUCCESS
	syscall 

.data

addr1str:
	.asciiz "static buffer address: %d\n"

addr2str:
	.asciiz "heap allocated address: %d\n"


READLINE_BUFFER_SIZE = 256
readline_buffer:
	.space READLINE_BUFFER_SIZE

printf_args:
        .align 2
        .word 0,0,0

heap_end_addr:
	.align 2
	.word 0

heap_begin: