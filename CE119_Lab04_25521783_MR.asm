.data
cap:	.word 7, 2
	.word -7, 2
	.word 7, -2
	.word -7, -2
	.word 0x80000000, -1
sotest:	.word -2147483648, -123, 0, 2147483647
buf:	.space 12
tb1:	.asciiz "div_sw: "
phay:	.asciiz ", "
tb2:	.asciiz "   div: "

.text
.globl main
main:
# so sanh div_sw voi div
	la $s0, cap
	li $s1, 0
	li $s2, 5
lap:
	lw $s3, 0($s0)
	lw $s4, 4($s0)

	move $a0, $s3
	move $a1, $s4
	jal div_sw
	move $s5, $v0
	move $s6, $v1

	la $a0, tb1
	li $v0, 4
	syscall
	move $a0, $s5
	li $v0, 1
	syscall
	la $a0, phay
	li $v0, 4
	syscall
	move $a0, $s6
	li $v0, 1
	syscall

	div $s3, $s4
	mflo $s5
	mfhi $s6

	la $a0, tb2
	li $v0, 4
	syscall
	move $a0, $s5
	li $v0, 1
	syscall
	la $a0, phay
	li $v0, 4
	syscall
	move $a0, $s6
	li $v0, 1
	syscall
	li $a0, 10
	li $v0, 11
	syscall

	addi $s0, $s0, 8
	addi $s1, $s1, 1
	bne $s1, $s2, lap

	li $a0, 10
	li $v0, 11
	syscall

# test itoa
	la $s0, sotest
	li $s1, 0
	li $s2, 4
lapit:
	lw $a0, 0($s0)
	la $a1, buf
	jal itoa
	li $a0, 10
	li $v0, 11
	syscall
	addi $s0, $s0, 4
	addi $s1, $s1, 1
	bne $s1, $s2, lapit

	li $v0, 10
	syscall

# div_sw: chia co dau, goi divu_sw
div_sw:
	addi $sp, $sp, -12
	sw $ra, 8($sp)
	sw $s0, 4($sp)
	sw $s1, 0($sp)
	move $s0, $a0
	move $s1, $a1
	bgez $a0, ds_b
	subu $a0, $zero, $a0
ds_b:
	bgez $a1, ds_chia
	subu $a1, $zero, $a1
ds_chia:
	jal divu_sw
	xor $t0, $s0, $s1
	bgez $t0, ds_du
	subu $v0, $zero, $v0
ds_du:
	mul $t1, $v0, $s1		# so du = so bi chia - thuong * so chia
	subu $v1, $s0, $t1
	lw $s1, 0($sp)
	lw $s0, 4($sp)
	lw $ra, 8($sp)
	addi $sp, $sp, 12
	jr $ra

# itoa: in so co dau (in dau - roi goi utoa)
itoa:
	addi $sp, $sp, -12
	sw $ra, 8($sp)
	sw $s0, 4($sp)
	sw $s1, 0($sp)
	move $s0, $a0
	move $s1, $a1
	bgez $s0, it_duong
	li $a0, 45
	li $v0, 11
	syscall
	subu $s0, $zero, $s0
it_duong:
	move $a0, $s0
	move $a1, $s1
	jal utoa
	move $a0, $s1
	li $v0, 4
	syscall
	lw $s1, 0($sp)
	lw $s0, 4($sp)
	lw $ra, 8($sp)
	addi $sp, $sp, 12
	jr $ra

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
