extern var __bss_start: u8;
extern var __bss_end: u8;
extern var __kernel_end: u8;

const uart = @import("uart.zig");
const memory = @import("memory.zig");
const tests = @import("tests.zig");
const exceptions = @import("exceptions.zig");
const frame = @import("frame.zig");
const fdt = @import("fdt.zig");

comptime {
    _ = exceptions;
}

const panic_mod = @import("panic.zig");
pub const panic = panic_mod.panic;

export fn kmain(dtb_ptr: usize) callconv(.c) noreturn {
    uart.puts("Hello from octa, the famous new kernel! \n");
    uart.puts("dtb_ptr = ");
    uart.putHex(dtb_ptr);
    uart.puts("\n");
    uart.puts("UART base = ");
    uart.putHex(0x0900_0000);
    uart.puts("\n");
    uart.puts("CurrentEL = ");
    uart.putHex(currentEL());
    uart.puts("\n");
    uart.puts("__bss_start  = ");
    uart.putHex(@intFromPtr(&__bss_start));
    uart.puts("\n");
    uart.puts("__bss_end    = ");
    uart.putHex(@intFromPtr(&__bss_end));
    uart.puts("\n");
    uart.puts("__kernel_end = ");
    uart.putHex(@intFromPtr(&__kernel_end));
    uart.puts("\n");

    const dtb_addr: usize = if (dtb_ptr != 0) dtb_ptr else 0x47f0_0000;
    uart.puts("dtb_addr = ");
    uart.putHex(dtb_addr);
    uart.puts("\n");
    fdt.dumpHeader(dtb_addr);

    var mem_start: usize = 0;
    var mem_size: usize = 0;
    if (!fdt.findMemory(dtb_addr, &mem_start, &mem_size)) {
        panic_mod.fatal("FDT memory node not found");
    }
    const mem_end = mem_start + mem_size;
    uart.puts("FDT memory start = ");
    uart.putHex(mem_start);
    uart.puts("\n");
    uart.puts("FDT memory size  = ");
    uart.putHex(mem_size);
    uart.puts("\n");
    uart.puts("FDT memory end   = ");
    uart.putHex(mem_end);
    uart.puts("\n");

    memory.init();
    memory.dump();
    frame.init(mem_start, mem_end);
    frame.dump();
    tests.run();
    while (true) {
        asm volatile ("wfe");
    }
}
fn currentEL() usize {
    var value: usize = 0;

    asm volatile (
        \\mrs %[value], CurrentEL
        \\lsr %[value], %[value], #2
        : [value] "=r" (value),
    );
    return value;
}
