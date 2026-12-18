#ifndef ARCH_X86_IO
#define ARCH_X86_IO

#include <stdint.h>

static inline void outb(uint16_t port, uint8_t value) {}

static inline uint8_t inb(uint16_t port) {}

static inline void io_wait() {
	outb(0x80, 0);
}