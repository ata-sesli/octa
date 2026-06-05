const UART0_BASE: usize = 0x0900_0000;
const UARTDR: usize = UART0_BASE + 0x00;

fn putc(c: u8) void {
    const dr: *volatile u32 = @ptrFromInt(UARTDR);
    dr.* = c;
}

fn puts(s: []const u8) void {
    for (s) |c| {
        if (c == '\n'){
            putc('\r');
        }
        putc(c);
    }
}
export fn kmain() callconv(.c) noreturn{
    puts("Hello from octa, the famous new kernel! \n");
    while (true) {
        asm volatile ("wfe");
    }
}