    /*
    The multiboot standard does not define the value of the stack pointer register
    (esp) and it is up to the kernel to provide a stack. This allocates room for a
    small stack by creating a symbol at the bottom of it, then allocating 16384
    bytes for it, and finally creating a symbol at the top. The stack grows
    downwards on x86. The stack is in its own section so it can be marked nobits,
    which means the kernel file is smaller because it does not contain an
    uninitialized stack. The stack on x86 must be 16-byte aligned according to the
    System V ABI standard and de-facto extensions. The compiler will assume the
    stack is properly aligned and failure to align the stack will result in
    undefined behavior.
    */
    .section .bss
    .align 16
stack_bottom:
    .skip 16384 # 16 KiB
stack_top:

	.text
	.globl _start
start:
_start:
	jmp	multiboot_entry

	/* Align 64 bits boundary.  */
	.align	8

	/* Multiboot header.  */
    .section .multiboot
multiboot_header:
	/* magic */
	.long 0xe85250d6
	/* ISA: i386 */
	.long 0
	/* Header length.  */
	.long	multiboot_header_end - multiboot_header
	/* checksum */
	.long	-(0xe85250d6 + (multiboot_header_end - multiboot_header))
	.short 0
	.short 0
	.long 8
multiboot_header_end:

multiboot_entry:
	/* Initialize the stack pointer.  */
	movl	$(stack_top), %esp

	/* Reset EFLAGS.  */
	pushl	$0
	popf

	/* Push the pointer to the Multiboot information structure.  */
	pushl	%ebx
	/* Push the magic value.  */
	pushl	%eax

	/* Now enter the C main function...  */
	call	_kmain

	/* Halt.  */
    pushl	$halt_message
	pushl   $10
	call	write_string

loop:	hlt
	jmp	loop

halt_message:
	.asciz	"Halted."