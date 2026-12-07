.text
.globl main
main:
# chuong trinh do so lenh
	li $a0, 0xFFFFFFFF
	li $a1, 0
	jal multu_sw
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
