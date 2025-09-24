SYSCALL_PRINT_INT = 1		# $a0 int
#SYSCALL_PRINT_FLOAT = 2		# $f12 float
#SYSCALL_PRINT_DOUBLE = 3 	# $f12 and $f13 double
SYSCALL_PRINT_STRING = 4	# $a0 char*
SYSCALL_PRINT_CHAR = 11		# $a0 char
SYSCALL_READ_INT = 5		# $v0 int
#SYSCALL_READ_FLOAT = 6		# $f0 float
#SYSCALL_READ_DOUBLE = 7 	# $f0 and $f1 double
SYSCALL_READ_STRING = 8		# $a0 char*, $a1 int size
SYSCALL_READ_CHAR   = 12	# $v0 char
#SYSCALL_FILE_OPEN = 13		# $a0 char* filename, $a1 int flags, $a2 mode_t -> $v0 fd
#SYSCALL_FILE_READ = 14		# $a0 fd, $a1 void*, $a2 int (bytes to read)
#SYSCALL_FILE_WRITE = 15
#SYSCALL_FILE_CLOSE = 16
SYSCALL_PROC_SBRK = 9
SYSCALL_PROC_EXIT = 10
SYSCALL_PROC_EXITCODE = 17


EXIT_SUCCESS = 0
EXIT_FAILURE = 1

.text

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

main:

main_epi:
	li $v0, SYSCALL_PROC_EXIT
	li $a0, EXIT_SUCCESS
	syscall



.data

