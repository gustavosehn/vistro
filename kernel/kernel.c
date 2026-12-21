// SPDX-License-Identifier: GPL-2.0-or-later
// Copyright (C) Gustavo Sehn 2026

#include <../drivers/tty/tty.h>

int x = 10;
int y = 5;

void kernel_main() {
	
	put_char('B', x, y);
	
	while (1) {
		__asm__ volatile ("hlt");
	}
}