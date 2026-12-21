# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) Gustavo Sehn 2026

CC = i686-elf-gcc
LD = i686-elf-ld
NASM = nasm

BUILD_DIR = ../build
OBJ_DIR = $(BUILD_DIR)/drivers
TARGET = $(BUILD_DIR)/drivers.o

CFLAGS = -m32 -std=gnu11 -O2 -Wall -Wextra -ffreestanding -fno-stack-protector -fno-pic -fno-pie -fno-asynchronous-unwind-tables -fno-unwind-tables -nostdlib -I.
NASMFLAGS = -f elf32

IS_WINDOWS := $(if $(filter Windows_NT,$(OS)),yes,)

ifeq ($(IS_WINDOWS),yes)
SHELL := cmd.exe
endif

mkdir_cmd = $(if $(IS_WINDOWS),if not exist "$(1)" mkdir "$(1)",mkdir -p "$(1)")
rm_dir_cmd = $(if $(IS_WINDOWS),if exist "$(1)" rmdir /s /q "$(1)",rm -rf "$(1)")
rm_file_cmd = $(if $(IS_WINDOWS),if exist "$(subst /,\\,$(1))" del /f /q "$(subst /,\\,$(1))",rm -f "$(1)")

rwildcard = $(wildcard $(1)$(2)) $(foreach d,$(wildcard $(1)*),$(call rwildcard,$(d)/,$(2)))

C_SOURCES := $(call rwildcard,./,*.c)
ASM_SOURCES := $(call rwildcard,./,*.asm)

C_OBJECTS := $(patsubst ./%.c,$(OBJ_DIR)/%.o,$(C_SOURCES))
ASM_OBJECTS := $(patsubst ./%.asm,$(OBJ_DIR)/%.o,$(ASM_SOURCES))
OBJECTS := $(C_OBJECTS) $(ASM_OBJECTS)

.PHONY: all clean

all: $(TARGET)

$(TARGET): $(OBJECTS)
	@$(call mkdir_cmd,$(BUILD_DIR))
	$(LD) -r -o $@ $^

$(OBJ_DIR)/%.o: %.c
	@$(call mkdir_cmd,$(dir $@))
	$(CC) $(CFLAGS) -c $< -o $@

$(OBJ_DIR)/%.o: %.asm
	@$(call mkdir_cmd,$(dir $@))
	$(NASM) $(NASMFLAGS) -o $@ $<

clean:
	@$(call rm_dir_cmd,$(OBJ_DIR))
	@$(call rm_file_cmd,$(TARGET))
