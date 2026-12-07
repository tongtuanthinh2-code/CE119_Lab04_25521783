.text
.globl main
main:
# buoc 1.2
	li $t0, 0x7FFFFFFF
	li $t1, 0x00000001
	addu $t2, $t0, $t1

	li $t0, 0xFFFFFFFF
	li $t1, 0x00000001
	addu $t2, $t0, $t1

	li $t2, 0x12345678
	li $t0, 0xFFFFFFFF
	li $t1, 0x00000001
	add $t2, $t0, $t1

# add cap 1 -> tran, MARS bao loi
	li $t2, 0x12345678
	li $t0, 0x7FFFFFFF
	li $t1, 0x00000001
	add $t2, $t0, $t1

	li $v0, 10
	syscall
