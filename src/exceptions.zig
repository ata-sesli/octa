const uart = @import("uart.zig");

fn halt() noreturn {
    while (true) {
        asm volatile ("wfe");
    }
}

fn readEsrEl1() usize {
    var value: usize = 0;
    asm volatile (
        \\mrs %[value], ESR_EL1
        : [value] "=r" (value),
    );
    return value;
}

fn readElrEl1() usize {
    var value: usize = 0;
    asm volatile (
        \\mrs %[value], ELR_EL1
        : [value] "=r" (value),
    );
    return value;
}

fn readFarEl1() usize {
    var value: usize = 0;
    asm volatile (
        \\mrs %[value], FAR_EL1
        : [value] "=r" (value),
    );
    return value;
}

fn printCommon(name: []const u8) void {
    uart.puts("\nEXCEPTION: ");
    uart.puts(name);
    uart.puts("\n");

    uart.puts("ESR_EL1 = ");
    uart.putHex(readEsrEl1());
    uart.puts("\n");

    uart.puts("ELR_EL1 = ");
    uart.putHex(readElrEl1());
    uart.puts("\n");

    uart.puts("FAR_EL1 = ");
    uart.putHex(readFarEl1());
    uart.puts("\n");
}

export fn exception_sync_current() callconv(.c) noreturn {
    printCommon("sync current EL");
    halt();
}

export fn exception_irq_current() callconv(.c) noreturn {
    printCommon("irq current EL");
    halt();
}

export fn exception_fiq_current() callconv(.c) noreturn {
    printCommon("fiq current EL");
    halt();
}

export fn exception_serror_current() callconv(.c) noreturn {
    printCommon("serror current EL");
    halt();
}

export fn exception_sync_lower() callconv(.c) noreturn {
    printCommon("sync lower EL");
    halt();
}

export fn exception_irq_lower() callconv(.c) noreturn {
    printCommon("irq lower EL");
    halt();
}

export fn exception_fiq_lower() callconv(.c) noreturn {
    printCommon("fiq lower EL");
    halt();
}

export fn exception_serror_lower() callconv(.c) noreturn {
    printCommon("serror lower EL");
    halt();
}