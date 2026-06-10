# octa

`octa` is a small experimental AArch64 kernel written in Zig. It currently targets QEMU's `virt` machine and boots as a freestanding ELF image.

The project is in an early bring-up stage. The current focus is basic kernel startup, UART output, exception reporting, early memory allocation, FDT memory discovery, and a simple physical frame allocator.

## Current status

Implemented so far:

- AArch64 boot assembly in `boot.S`
  - Disables the MMU at startup.
  - Sets up a small boot stack.
  - Installs the EL1 exception vector table.
  - Clears `.bss`.
  - Calls Zig `kmain`.
- UART output through the QEMU PL011 UART at `0x0900_0000`.
- Basic panic/fatal handling in `src/panic.zig`.
- EL1 exception vector stubs in `exception.S` and handlers in `src/exceptions.zig`.
- FDT parsing in `src/fdt.zig` to find the RAM range from the device tree.
- Early bump allocation in `src/memory.zig`.
- Bitmap-backed physical frame allocation in `src/frame.zig`.
- Compile-time-selected kernel tests in `src/tests.zig`.

Not implemented yet:

- Virtual memory / paging setup. `src/paging.zig` exists but is not implemented yet.
- Drivers beyond UART.
- Scheduling, processes, syscalls, filesystems, or userspace.
- A general test runner. Some tests intentionally panic or trap, so only one active test is selected at a time.

## Repository layout

```text
boot.S              AArch64 boot entry and early setup
exception.S         AArch64 exception vector table
linker.ld           Kernel linker script
build.zig           Zig build definition
commands.md         Quick command notes
src/main.zig        Kernel entry point and boot/runtime info printing
src/uart.zig        UART output helpers
src/panic.zig       Panic and fatal halt handling
src/exceptions.zig  Exception handlers and ESR/ELR/FAR printing
src/fdt.zig         Minimal flattened device tree parsing
src/memory.zig      Early bump allocator and memory helpers
src/frame.zig       Physical frame allocator
src/tests.zig       Selectable bring-up tests
src/paging.zig      Paging placeholder
```

## Requirements

- Zig `0.16.0` or compatible recent Zig build.
- `qemu-system-aarch64`.
- Optional: LLVM tools such as `llvm-objdump` for debugging disassembly.

## Build

```sh
zig build
```

The kernel ELF is written to:

```text
zig-out/bin/octa.elf
```

## Run in QEMU

Basic run:

```sh
qemu-system-aarch64 \
  -M virt \
  -m 128M \
  -cpu cortex-a57 \
  -nographic \
  -serial mon:stdio \
  -kernel zig-out/bin/octa.elf
```

If you are loading an external device tree blob at the fallback address used by the kernel:

```sh
qemu-system-aarch64 \
  -M virt \
  -m 128M \
  -cpu cortex-a57 \
  -nographic \
  -serial mon:stdio \
  -kernel zig-out/bin/octa.elf \
  -device loader,file=virt.dtb,addr=0x47f00000
```

`kmain` accepts a DTB pointer from the boot path. If that pointer is zero, the kernel currently falls back to `0x47f0_0000`.

## Runtime output

On boot, the kernel prints basic runtime information such as:

- DTB pointer.
- UART base.
- Current exception level.
- BSS/kernel-end linker symbols.
- FDT memory start, size, and end.
- Early heap state.
- Frame allocator state.
- Output from the currently selected test.

## Selecting tests

Tests are selected in `src/tests.zig`:

```zig
const ACTIVE_TEST: Test = .frame_alloc;
```

Available tests currently include:

- `.none`
- `.heap_ok`
- `.bounds_panic`
- `.brk_exception`
- `.frame_alloc`

Only one test should be active at a time. Some tests intentionally do not return normally:

- `.bounds_panic` triggers Zig bounds checking / panic handling.
- `.brk_exception` triggers a synchronous exception with `brk #0`.

Normal tests such as `.heap_ok` and `.frame_alloc` are useful for continuing boot after the test runs.

## Debugging exceptions

The exception handlers print:

```text
ESR_EL1
ELR_EL1
FAR_EL1
```

To map `ELR_EL1` back to code, use LLVM objdump, for example:

```sh
/opt/homebrew/opt/llvm/bin/llvm-objdump \
  --arch-name=aarch64 \
  -d zig-out/bin/octa.elf \
  --start-address=0x400168d0 \
  --stop-address=0x40016910
```

Adjust the address range around the reported `ELR_EL1` value.

## Notes

This is a learning/bring-up kernel. The code favors explicit output and simple mechanisms over abstraction while the low-level pieces are being validated.
