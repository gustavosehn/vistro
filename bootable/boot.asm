; SPDX-License-Identifier: GPL-2.0-or-later
; Copyright (C) Gustavo Sehn 2026

KERNEL_LOAD_ADDR    equ 0x100000
KERNEL_STAGE_ADDR   equ 0x10000
KERNEL_STAGE_SEG    equ 0x1000
KERNEL_STACK_TOP    equ 0x90000
SECTORS_PER_TRACK   equ 18
FLOPPY_HEADS        equ 2

%ifndef KERNEL_SECTORS
%define KERNEL_SECTORS 1024
%endif

section .boot

global _start
extern kernel_main

bits 16
_start:
	cli
	xor ax, ax
	mov ds, ax
	mov es, ax
	mov ss, ax
	mov sp, 0x7c00
	sti
	mov [boot_drive], dl
	mov word [dest_segment], KERNEL_STAGE_SEG
	mov word [dest_offset], 0
	mov word [current_lba], 1
	mov word [sectors_left], KERNEL_SECTORS

.load_loop:
	cmp word [sectors_left], 0
	je .loaded
	call .compute_chs
	call .read_sector
	inc word [current_lba]
	dec word [sectors_left]
	add word [dest_offset], 512
	jnc .load_loop
	add word [dest_segment], 0x1000
	jmp .load_loop

.loaded:
	cli
	call .enable_a20
	lgdt [gdt_descriptor]
	mov eax, cr0
	or eax, 1
	mov cr0, eax
	jmp dword 0x08:protected_mode

.compute_chs:
	mov ax, [current_lba]
	xor dx, dx
	mov bx, SECTORS_PER_TRACK
	div bx
	inc dx
	mov [chs_sector], dl
	xor dx, dx
	mov bx, FLOPPY_HEADS
	div bx
	mov [chs_cylinder], ax
	mov [chs_head], dl
	ret

.read_sector:
	mov byte [retry_count], 3

.retry:
	mov ah, 0x02
	mov al, 1
	mov ch, [chs_cylinder]
	mov cl, [chs_sector]
	mov dh, [chs_head]
	mov dl, [boot_drive]
	mov es, [dest_segment]
	mov bx, [dest_offset]
	int 0x13
	jnc .read_done
	dec byte [retry_count]
	jz .read_failed
	mov ah, 0x00
	mov dl, [boot_drive]
	int 0x13
	jmp .retry

.read_failed:
	cli
.hang_16:
	hlt
	jmp .hang_16

.read_done:
	ret

.enable_a20:
	in al, 0x92
	test al, 2
	jnz .a20_done
	or al, 2
	out 0x92, al
.a20_done:
	ret

bits 32
protected_mode:
	mov ax, 0x10
	mov ds, ax
	mov es, ax
	mov fs, ax
	mov gs, ax
	mov ss, ax
	mov esp, KERNEL_STACK_TOP
	cld
	mov esi, KERNEL_STAGE_ADDR
	mov edi, KERNEL_LOAD_ADDR
	mov ecx, KERNEL_SECTORS * 128
	rep movsd
	call kernel_main

.hang:
	cli
	hlt
	jmp .hang

align 4
gdt_start:
	dq 0
	dw 0xffff
	dw 0
	db 0
	db 10011010b
	db 11001111b
	db 0
	dw 0xffff
	dw 0
	db 0
	db 10010010b
	db 11001111b
	db 0
gdt_end:
gdt_descriptor:
	dw gdt_end - gdt_start - 1
	dd gdt_start

boot_drive:
	db 0
chs_cylinder:
	dw 0
chs_sector:
	db 0
chs_head:
	db 0
dest_segment:
	dw 0
dest_offset:
	dw 0
current_lba:
	dw 1
sectors_left:
	dw KERNEL_SECTORS
retry_count:
	db 0

times 510 - ($ - $$) db 0
dw 0xaa55
