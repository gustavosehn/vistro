// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) Gustavo Sehn 2026

void put_char(char c, int x, int y) {
	char *vga = (char *)0xB8000;
	vga[(y * 80 + x) * 2] = c;
	vga[(y * 80 + x) * 2 + 1] = 0x0F;
}