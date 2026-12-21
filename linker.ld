/* SPDX-License-Identifier: GPL-2.0-or-later */
/* Copyright (C) Gustavo Sehn 2026 */

ENTRY(_start)

SECTIONS
{
    . = 0x7c00;

    .boot : AT(0x7c00)
    {
        KEEP(*(.boot))
        . = ALIGN(512);
    }

    ASSERT(SIZEOF(.boot) <= 512, "bootloader exceeds 512 bytes")

    . = 0x100000;

    .text : AT(0x7e00)
    {
        *(.text)
        *(.text.*)
    }

    .rodata :
    {
        *(.rodata)
        *(.rodata.*)
    }

    .data :
    {
        *(.data)
        *(.data.*)
    }

    .bss (NOLOAD) :
    {
        *(.bss)
        *(.bss.*)
        *(COMMON)
    }

    ASSERT(. <= 0x100000 + 1024 * 512, "kernel exceeds 1024 sectors")

    /DISCARD/ :
    {
        *(.comment)
        *(.note*)
        *(.eh_frame*)
    }
}
