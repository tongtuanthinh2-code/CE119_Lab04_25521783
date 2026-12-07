.data
mang:	.word 0x7FFFFFFF, 0x00000001
	.word 0xFFFFFFFF, 0x00000001
	.word 0x80000000, 0x80000000
	.word 0x00000001, 0x00000002
	.word 0x40000000, 0x3FFFFFFF

.text
.globl main
main:
# buoc 1.3
	la $s0, mang
	li $s1, 0
	li $s2, 5
lap:
	lw $a0, 0($s0)
	lw $a1, 4($s0)
	jal add_flags
	move $a0, $v0
	move $a1, $v1
	jal print_pair
	addi $s0, $s0, 8
	addi $s1, $s1, 1
	bne $s1, $s2, lap

	li $v0, 10
	syscall

# add_flags: $v0 = a + b, $v1 = C + 2V
add_flags:
	addu $v0, $a0, $a1
	sltu $t0, $v0, $a0		# C
	xor $t1, $a0, $v0
	xor $t2, $a1, $v0
	and $t3, $t1, $t2
	srl $t3, $t3, 31		# V
	sll $t3, $t3, 1
	or $v1, $t0, $t3
	jr $ra

# print_pair (cap san)
print_pair:
	move $t9, $a1
	li $v0, 34
	syscall
	li $a0, 32
	li $v0, 11
	syscall
	move $a0, $t9
	li $v0, 34
	syscall
	li $a0, 10
	li $v0, 11
	syscall
	jr $ra
