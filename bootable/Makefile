# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) Gustavo Sehn 2026

LD = i686-elf-ld
NASM = nasm
BUILD_DIR = ../build
OBJ_DIR = $(BUILD_DIR)/bootable
TARGET = $(BUILD_DIR)/bootable.o
SOURCE = boot.asm
KERNEL_SECTORS = 1024
NASMFLAGS = -f elf32 -DKERNEL_SECTORS=$(KERNEL_SECTORS)

IS_WINDOWS := $(if $(filter Windows_NT,$(OS)),yes,)

ifeq ($(IS_WINDOWS),yes)
SHELL := cmd.exe
endif

mkdir_cmd = $(if $(IS_WINDOWS),if not exist "$(1)" mkdir "$(1)",mkdir -p "$(1)")
rm_dir_cmd = $(if $(IS_WINDOWS),if exist "$(1)" rmdir /s /q "$(1)",rm -rf "$(1)")
rm_file_cmd = $(if $(IS_WINDOWS),if exist "$(subst /,\\,$(1))" del /f /q "$(subst /,\\,$(1))",rm -f "$(1)")

.PHONY: all clean

all: $(TARGET)

$(TARGET): $(OBJ_DIR)/boot.o
	@$(call mkdir_cmd,$(BUILD_DIR))
	$(LD) -r -o $@ $^

$(OBJ_DIR)/boot.o: $(SOURCE)
	@$(call mkdir_cmd,$(OBJ_DIR))
	$(NASM) $(NASMFLAGS) -o $@ $<

clean:
	@$(call rm_dir_cmd,$(OBJ_DIR))
	@$(call rm_file_cmd,$(TARGET))
