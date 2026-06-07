extern var __bss_start: u8;
extern var __bss_end: u8;
extern var __kernel_end: u8;

const uart = @import("uart.zig");
const std = @import("std");
const memory = @import("memory.zig");
const exceptions = @import("exceptions.zig");

comptime {
    _ = exceptions;
}

const panic_mod = @import("panic.zig");
pub const panic = panic_mod.panic;

export fn kmain() callconv(.c) noreturn{
    uart.puts("Hello from octa, the famous new kernel! \n");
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
    memory.init();
    memory.dump();
    uart.puts("before allocate\n");  
    const a = memory.allocate(2, 16) orelse panic_mod.fatal("alloc a failed");
    uart.puts("a.len = ");
    uart.putHex(a.len);
    uart.puts("\n");
    uart.puts("before bad write\n");
    const index: usize = 2;
    a[index] = 0;
    uart.puts("after bad write\n");
    const b = memory.allocate(128, 16) orelse {
        panic_mod.fatal("alloc b failed");
    };
    uart.puts("alloc a = ");
    uart.putHex(@intFromPtr(a.ptr));
    uart.puts("\n");
    uart.puts("alloc b = ");
    uart.putHex(@intFromPtr(b.ptr));
    uart.puts("\n");
    memory.dump();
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