# Requires: gdisk (sgdisk), dosfstools (mkfs.fat), and mtools (mcopy).
# Usage: make disk ARCH=x86_64
# QEMU console: CONSOLE=ramfb (default) or CONSOLE=serial.
# Put extra files in esp/ (e.g. esp/kernel -> /kernel on the ESP), or set
# ESP_DIR to another directory. The prekernel always supplies EFI/BOOT/BOOT*.EFI.
ARCH ?= x86_64
BUILD_DIR ?= build/$(ARCH)
ESP_DIR ?= esp
ESP_SIZE_MIB ?= 64

QEMU ?= qemu-system-$(ARCH)
QEMUFLAGS ?=
CONSOLE ?= ramfb
SMP ?= 1
MEM ?= 2G

ifeq ($(CONSOLE),ramfb)
CONSOLE_FLAGS := -vga none -device ramfb -serial none
else ifeq ($(CONSOLE),serial)
CONSOLE_FLAGS := -vga none -serial mon:stdio -nographic
else
$(error Unsupported CONSOLE '$(CONSOLE)'; use ramfb or serial)
endif

MACHINE_x86_64 := -M q35,smm=off
MACHINE_riscv64 := -M virt,acpi=off -cpu rv64
MACHINE := $(MACHINE_$(ARCH))

LLVM_TARGET_x86_64 := x86_64-linux-gnu
LLVM_TARGET_riscv64 := riscv64-linux-gnu
LLVM_TARGET := $(LLVM_TARGET_$(ARCH))

CLANG_x86_64 := clang --target=$(LLVM_TARGET) -mgeneral-regs-only
CLANG_riscv64 := clang --target=$(LLVM_TARGET) -march=rv64gc -mabi=lp64d
CLANG := $(CLANG_$(ARCH))

OBJCOPY := llvm-objcopy --target=$(LLVM_TARGET)

ODIN_TARGET_x86_64 := freestanding_amd64_sysv
ODIN_TARGET_riscv64 := freestanding_riscv64
ODIN_TARGET := $(ODIN_TARGET_$(ARCH))

EFI_BOOT_x86_64 := BOOTX64.EFI
EFI_BOOT_aarch64 := BOOTAA64.EFI
EFI_BOOT_riscv64 := BOOTRISCV64.EFI
EFI_BOOT := $(EFI_BOOT_$(ARCH))

.DEFAULT_GOAL := image
.PHONY: image FORCE

image: $(BUILD_DIR)/image.hdd

# Keep the cross file outside Meson's directory so it survives --wipe.
$(BUILD_DIR)/prekernel-cross.ini: Makefile scripts/write-cross-file.sh
	@sh scripts/write-cross-file.sh "$@" "$(ARCH)" $(CLANG)

# Make owns the Odin archive outside Meson's build directory. Build it before
# configuration so find_library() can resolve it, and preserve it across --wipe.
$(BUILD_DIR)/prekernel/meson-private/coredata.dat: $(BUILD_DIR)/prekernel-cross.ini | $(BUILD_DIR)/odin_prekernel/libodin.a
	meson setup $(if $(wildcard $@),--wipe) --cross-file $< $(BUILD_DIR)/prekernel prekernel

$(BUILD_DIR)/odin_prekernel/libodin.a: scripts/build-odin.sh FORCE
	sh scripts/build-odin.sh "$@" "$(ODIN_TARGET)" $(AR)

$(BUILD_DIR)/prekernel/prekernel.efi: $(BUILD_DIR)/odin_prekernel/libodin.a $(BUILD_DIR)/prekernel/meson-private/coredata.dat
	meson compile -C $(BUILD_DIR)/prekernel
	llvm-objcopy -O binary $(BUILD_DIR)/prekernel/prekernel $(BUILD_DIR)/prekernel/prekernel.efi

# Rebuild each time so additions, edits, and removals in ESP_DIR are reflected.
# No mounts, loop devices, or root privileges are needed. Build in a temporary
# directory so a failed build leaves the previous disk image intact.
$(BUILD_DIR)/image.hdd: $(BUILD_DIR)/prekernel/prekernel.efi scripts/build-image.sh FORCE
	@sh scripts/build-image.sh "$@" "$(BUILD_DIR)/prekernel/prekernel.efi" \
		"$(ESP_DIR)" "$(ESP_SIZE_MIB)" "$(EFI_BOOT)" "$(ARCH)"

FORCE:

edk2-ovmf:
	curl -L https://github.com/osdev0/edk2-ovmf-nightly-bins/releases/download/20261011T032315Z/edk2-ovmf.tar.gz | gunzip | tar -xf -

.PHONY: qemu
qemu: edk2-ovmf
	$(QEMU) $(QEMUFLAGS) -s \
		$(MACHINE) -smp $(SMP) -m $(MEM) \
		-device pcie-root-port,bus=pcie.0,id=pcisw0 \
		-device qemu-xhci,bus=pcisw0 -device usb-kbd \
		-drive if=pflash,unit=0,format=raw,file=edk2-ovmf/ovmf-code-$(ARCH).fd,readonly=on \
		-drive if=none,id=hd0,format=raw,file=$(BUILD_DIR)/image.hdd,cache=none \
		-device ahci,id=achi0 \
		-device ide-hd,drive=hd0,bus=achi0.0 \
		$(CONSOLE_FLAGS)
