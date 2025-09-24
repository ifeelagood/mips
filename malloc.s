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

# Args:
# 	$a0 number of bytes to allocate
# 	$a1 alignment
# Returns:
# 	$v0 start address
malloc:
	lw $t0, heap_end_addr
	move $t4, $a1


	# addr - addr % alignment + alignment if addr % alignment != 0
	rem $t1, $t0, $a1 

	move $t3, $t0
	
	beqz $t1, malloc_start_addr_aligned

	sub $t2, $a1, $t1 # temp = alignment - addr % alignment
	add $t3, $t0, $t2 # addr = addr + temp

	add $a0, $a0, $t2 # n += temp ( allocate more )

malloc_start_addr_aligned:
	li $v0, SYSCALL_PROC_SBRK
	syscall 

	# update heap end addr
	add $t5, $t0, $t4	
	sw $t5, heap_end_addr
	
malloc_epi:
	move $v0, $t3 # start address 

	jr $ra


main: 
	
	# init heap
	HEAP_ALLOC_SIZE = 20

	la $t0, heap_begin
	sw $t0, heap_end_addr

	li $a0, HEAP_ALLOC_SIZE
	li $a1, 4
	jal malloc 

	move $t2, $v0
	

fill_init:
	move $s0, $v0
	add $s1, $s0, HEAP_ALLOC_SIZE
fill_cond:
	bge $s0, $s1, fill_end
fill_body:
	li $v0, SYSCALL_PRINT_INT
	move $a0, $s0 
	syscall 

	li $v0, SYSCALL_PRINT_STRING
	la $a0, newline 
	syscall


fill_step:
	add $s0, $s0, 1
	b fill_cond 
fill_end:


main_epi:
	li $v0, EXIT_SUCCESS
	
	li $ra, 0x8000000c
	jr $ra


.data

newline: .asciiz "\n"

heap_end_addr:
	.word 0

heap_begin: