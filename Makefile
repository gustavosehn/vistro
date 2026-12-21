# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) Gustavo Sehn 2026

CC = i686-elf-gcc
LD = i686-elf-ld
OBJCOPY = i686-elf-objcopy
QEMU = qemu-system-i386

IS_WINDOWS := $(if $(filter Windows_NT,$(OS)),yes,)

ifeq ($(IS_WINDOWS),yes)
SHELL := cmd.exe
endif

mkdir_cmd = $(if $(IS_WINDOWS),if not exist "$(1)" mkdir "$(1)",mkdir -p "$(1)")
rm_dir_cmd = $(if $(IS_WINDOWS),if exist "$(1)" rmdir /s /q "$(1)",rm -rf "$(1)")
rm_file_cmd = $(if $(IS_WINDOWS),if exist "$(subst /,\\,$(1))" del /f /q "$(subst /,\\,$(1))",rm -f "$(1)")

.PHONY: all clean run FORCE

all: build/vistro.img

build/bootable.o: FORCE
	$(MAKE) -C bootable

build/kernel.o: FORCE
	$(MAKE) -C kernel

build/drivers.o: FORCE
	$(MAKE) -C drivers

build/vistro.elf: build/bootable.o build/kernel.o build/drivers.o linker.ld
	@$(call mkdir_cmd,build)
	$(LD) -T linker.ld -o $@ build/bootable.o build/kernel.o build/drivers.o

build/vistro.bin: build/vistro.elf
	$(OBJCOPY) -O binary $< $@

build/vistro.img: build/vistro.bin FORCE
	$(OBJCOPY) -I binary -O binary --pad-to=1474560 $< $@
	@$(call rm_dir_cmd,build/bootable)
	@$(call rm_dir_cmd,build/kernel)
	@$(call rm_dir_cmd,build/drivers)
	@$(call rm_file_cmd,build/bootable.o)
	@$(call rm_file_cmd,build/kernel.o)
	@$(call rm_file_cmd,build/drivers.o)
	@$(call rm_file_cmd,build/vistro.elf)
	@$(call rm_file_cmd,build/vistro.bin)

run: build/vistro.img
	$(QEMU) -fda build/vistro.img

clean:
	$(MAKE) -C bootable clean
	$(MAKE) -C kernel clean
	$(MAKE) -C drivers clean
	@$(call rm_dir_cmd,build)

FORCE:
