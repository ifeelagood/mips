SYSCALL_PRINT_INT = 1		# $a0 int
SYSCALL_PRINT_FLOAT = 2		# $f12 float
SYSCALL_PRINT_DOUBLE = 3 	# $f12 and $f13 double
SYSCALL_PRINT_STRING = 4	# $a0 char*
SYSCALL_PRINT_CHAR = 11		# $a0 char
SYSCALL_READ_INT = 5		# $v0 int
SYSCALL_READ_FLOAT = 6		# $f0 float
SYSCALL_READ_DOUBLE = 7 	# $f0 and $f1 double
SYSCALL_READ_STRING = 8		# $a0 char*, $a1 int size
SYSCALL_READ_CHAR   = 12		# $v0 char
SYSCALL_FILE_OPEN = 13		# $a0 char* filename, $a1 int flags, $a2 mode_t -> $v0 fd
SYSCALL_FILE_READ = 14		# $a0 fd, $a1 void*, $a2 int (bytes to read)
SYSCALL_FILE_WRITE = 15
SYSCALL_FILE_CLOSE = 16
SYSCALL_PROC_SBRK = 9
SYSCALL_PROC_EXIT = 10
SYSCALL_PROC_EXITCODE = 17


EXIT_SUCCESS = 0

.text
main: 
   li $v0, SYSCALL_PRINT_STRING
   la $a0, str
   syscall

   li $v0, EXIT_SUCCESS
   jr $ra

.data

str: .asciiz "Hello, World!"