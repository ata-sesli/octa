/*
 * octa boot code
 *
 * Assumes QEMU starts us in EL1.
 * Disables the MMU and caches, sets up the stack, and calls the Zig kernel.
 */

.section ".text.boot"
.global _start
.extern exception_vectors
_start:
    mov x20, x0
    // --- Disable MMU and Caches ---
    // Read the System Control Register for EL1.
    mrs x0, sctlr_el1

    // Clear the M bit (bit 0) to disable the MMU.
    bic x0, x0, #(1 << 0)
    // Clear the A bit (bit 1) to disable the alignment checks.
    bic x0, x0, #(1 << 1)
    // Clear the C bit (bit 2) to disable the Data Cache.
    // bic x0, x0, #(1 << 2)
    // Clear the I bit (bit 12) to disable the Instruction Cache.
    // bic x0, x0, #(1 << 12)
    // Write the modified value back.
    msr sctlr_el1, x0
    // Enable FP/SIMD access at EL1.
    mrs x0, cpacr_el1
    orr x0, x0, #(3 << 20)
    msr cpacr_el1, x0
    // Ensure all changes are applied before proceeding.
    isb

    // --- Setup Stack and Call Kernel ---
    ldr x0, =_boot_stack_top
    mov sp, x0
    mov fp, #0 // Clear frame pointer
    ldr x0, =exception_vectors
    msr vbar_el1, x0
    isb
    // --- Zero .bss ---
    ldr x0, =__bss_start      // x0 = current address
    ldr x1, =__bss_end        // x1 = end address

zero_bss:
    cmp x0, x1
    b.hs done_zero_bss        // if x0 >= x1, done
    str xzr, [x0], #8         // store 8 zero bytes, x0 += 8
    b zero_bss

done_zero_bss:
    mov x0, x20
    bl kmain

hang:
    wfe
    b hang

.section ".bss"
.align 16
_boot_stack_bottom:
    .space 4096 // 4 KiB stack
_boot_stack_top: