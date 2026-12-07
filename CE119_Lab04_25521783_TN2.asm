.data
cap:	.word 0xFFFFFFFF, 0xFFFFFFFF
	.word 0x80000000, 0x80000000
	.word 0x7FFFFFFF, 0x80000000
	.word 25521783, 25521783
	.word -25521783, 25521783

.text
.globl main
main:
# buoc 2.2
	li $a0, 9
	li $a1, 10
	jal multu_sw
	move $a0, $v1
	move $a1, $v0
	jal print_pair

	li $a0, 10
	li $v0, 11
	syscall

# buoc 2.3
	la $s0, cap
	li $s1, 0
	li $s2, 5
lap:
	lw $s3, 0($s0)
	lw $s4, 4($s0)

	move $a0, $s3
	move $a1, $s4
	jal multu_sw
	move $a0, $v1
	move $a1, $v0
	jal print_pair

	multu $s3, $s4
	mfhi $a0
	mflo $a1
	jal print_pair

	move $a0, $s3
	move $a1, $s4
	jal mult_sw
	move $a0, $v1
	move $a1, $v0
	jal print_pair

	mult $s3, $s4
	mfhi $a0
	mflo $a1
	jal print_pair

	li $a0, 10
	li $v0, 11
	syscall

	addi $s0, $s0, 8
	addi $s1, $s1, 1
	bne $s1, $s2, lap

	li $v0, 10
	syscall

# multu_sw: nhan khong dau, $v1:$v0 = tich 64 bit
multu_sw:
	move $t0, $a0
	li $t1, 0
	move $t2, $a1
	li $v0, 0
	li $v1, 0
	li $t3, 0
	li $t9, 32
mu_lap:
	andi $t4, $t2, 1
	beq $t4, $zero, mu_dich
	addu $v0, $v0, $t0
	sltu $t5, $v0, $t0		# nho tu nua thap
	addu $v1, $v1, $t1
	addu $v1, $v1, $t5
mu_dich:
	srl $t5, $t0, 31		# dich trai so bi nhan 64 bit
	sll $t1, $t1, 1
	or $t1, $t1, $t5
	sll $t0, $t0, 1
	srl $t2, $t2, 1
	addi $t3, $t3, 1
	bne $t3, $t9, mu_lap
	jr $ra

# mult_sw: nhan co dau, lay tri tuyet doi roi goi multu_sw
mult_sw:
	addi $sp, $sp, -8
	sw $ra, 4($sp)
	sw $s0, 0($sp)
	xor $s0, $a0, $a1
	bgez $a0, ms_b
	subu $a0, $zero, $a0
ms_b:
	bgez $a1, ms_nhan
	subu $a1, $zero, $a1
ms_nhan:
	jal multu_sw
	bgez $s0, ms_xong
	nor $v0, $v0, $zero		# doi dau tich 64 bit
	nor $v1, $v1, $zero
	addiu $v0, $v0, 1
	sltiu $t0, $v0, 1
	addu $v1, $v1, $t0
ms_xong:
	lw $s0, 0($sp)
	lw $ra, 4($sp)
	addi $sp, $sp, 8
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
