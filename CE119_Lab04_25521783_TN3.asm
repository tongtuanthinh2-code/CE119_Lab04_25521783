.data
cap:	.word 100, 7
	.word 0xFFFFFFFF, 10
	.word 7, 10
	.word 25521783, 10
	.word 12345, 0
giatri:	.word 0, 7, 10, 0xFFFFFFFF, 25521783, 1000000003
gt33:	.word 0xFFFFFFFF, 25521783, 9
buf:	.space 12
gach:	.asciiz " / "

.text
.globl main
main:
# buoc 3.2
	la $s0, cap
	li $s1, 0
	li $s2, 5
lap32:
	lw $s3, 0($s0)
	lw $s4, 4($s0)

	move $a0, $s3
	move $a1, $s4
	jal divu_sw
	move $a0, $v0
	move $a1, $v1
	jal print_pair

	divu $s3, $s4
	mflo $a0
	mfhi $a1
	jal print_pair

	addi $s0, $s0, 8
	addi $s1, $s1, 1
	bne $s1, $s2, lap32

	li $a0, 10
	li $v0, 11
	syscall

# buoc 3.3
	la $s0, giatri
	li $s1, 0
	li $s2, 6
lap33:
	lw $s3, 0($s0)
	move $a0, $s3
	la $a1, buf
	jal utoa
	la $a0, buf
	li $v0, 4
	syscall
	la $a0, gach
	li $v0, 4
	syscall
	move $a0, $s3
	li $v0, 36
	syscall
	li $a0, 10
	li $v0, 11
	syscall
	addi $s0, $s0, 4
	addi $s1, $s1, 1
	bne $s1, $s2, lap33

	li $a0, 10
	li $v0, 11
	syscall

# cau 3.3
	la $s0, gt33
	li $s1, 0
	li $s2, 3
	li $s4, 0xCCCCCCCD
lapc33:
	lw $s3, 0($s0)
	multu $s3, $s4
	mfhi $t0
	srl $t0, $t0, 3
	move $a0, $t0
	li $v0, 36
	syscall
	li $a0, 10
	li $v0, 11
	syscall
	addi $s0, $s0, 4
	addi $s1, $s1, 1
	bne $s1, $s2, lapc33

	li $v0, 10
	syscall

# divu_sw: $v0 = thuong, $v1 = so du, chia cho 0 thi $v0 = 0xFFFFFFFF
divu_sw:
	bne $a1, $zero, dv_batdau
	li $v0, -1
	move $v1, $a0
	jr $ra
dv_batdau:
	move $t0, $a0
	li $t1, 0
	li $t2, 0
	move $t3, $a1
	li $v0, 0
	li $t4, 0
	li $t9, 33
dv_lap:
	sll $v0, $v0, 1
	sltu $t5, $t1, $t3		# so chia <= so du ?
	bne $t5, $zero, dv_dich
	bne $t1, $t3, dv_tru
	sltu $t5, $t0, $t2
	bne $t5, $zero, dv_dich
dv_tru:
	sltu $t6, $t0, $t2		# tru 64 bit, $t6 la muon
	subu $t0, $t0, $t2
	subu $t1, $t1, $t3
	subu $t1, $t1, $t6
	ori $v0, $v0, 1
dv_dich:
	andi $t6, $t3, 1		# dich phai so chia 64 bit
	sll $t6, $t6, 31
	srl $t2, $t2, 1
	or $t2, $t2, $t6
	srl $t3, $t3, 1
	addi $t4, $t4, 1
	bne $t4, $t9, dv_lap
	move $v1, $t0
	jr $ra

# utoa: doi $a0 thanh chuoi o $a1, $v0 = so chu so
utoa:
	addi $sp, $sp, -16
	sw $ra, 12($sp)
	sw $s0, 8($sp)
	sw $s1, 4($sp)
	sw $s2, 0($sp)
	move $s0, $a0
	move $s1, $a1
	li $s2, 0
ut_lap:
	move $a0, $s0
	li $a1, 10
	jal divu_sw
	move $s0, $v0
	addi $t0, $v1, 48
	add $t1, $s1, $s2
	sb $t0, 0($t1)
	addi $s2, $s2, 1
	bne $s0, $zero, ut_lap
	add $t1, $s1, $s2
	sb $zero, 0($t1)
	move $a0, $s1
	li $a1, 0
	addi $a2, $s2, -1
	jal rev_range
	move $v0, $s2
	lw $s2, 0($sp)
	lw $s1, 4($sp)
	lw $s0, 8($sp)
	lw $ra, 12($sp)
	addi $sp, $sp, 16
	jr $ra

# utoa_hw: giong utoa nhung dung divu
utoa_hw:
	addi $sp, $sp, -16
	sw $ra, 12($sp)
	sw $s0, 8($sp)
	sw $s1, 4($sp)
	sw $s2, 0($sp)
	move $s0, $a0
	move $s1, $a1
	li $s2, 0
uh_lap:
	move $a0, $s0
	li $a1, 10
	divu $a0, $a1
	mflo $v0
	mfhi $v1
	move $s0, $v0
	addi $t0, $v1, 48
	add $t1, $s1, $s2
	sb $t0, 0($t1)
	addi $s2, $s2, 1
	bne $s0, $zero, uh_lap
	add $t1, $s1, $s2
	sb $zero, 0($t1)
	move $a0, $s1
	li $a1, 0
	addi $a2, $s2, -1
	jal rev_range
	move $v0, $s2
	lw $s2, 0($sp)
	lw $s1, 4($sp)
	lw $s0, 8($sp)
	lw $ra, 12($sp)
	addi $sp, $sp, 16
	jr $ra

# rev_range (lab 03): dao chuoi tu vi tri l den r
rev_range:
rv_lap:
	bge $a1, $a2, rv_xong
	add $t0, $a0, $a1
	add $t1, $a0, $a2
	lb $t2, 0($t0)
	lb $t3, 0($t1)
	sb $t3, 0($t0)
	sb $t2, 0($t1)
	addi $a1, $a1, 1
	addi $a2, $a2, -1
	j rv_lap
rv_xong:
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
