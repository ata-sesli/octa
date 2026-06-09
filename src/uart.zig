const UART0_BASE: usize = 0x0900_0000;
const UARTDR: usize = UART0_BASE + 0x00;

pub fn putc(c: u8) void {
    const dr: *volatile u32 = @ptrFromInt(UARTDR);
    dr.* = c;
}

pub fn puts(s: []const u8) void {
    for (s) |c| {
        if (c == '\n'){
            putc('\r');
        }
        putc(c);
    }
}
pub fn putHex(value: usize) void {
    puts("0x");
    if (value == 0) {
        putc('0');
        return;
    }
    var started = false;
    var shift: u6 = 60;
    
    while (true){
        const nibble: u8 = @intCast((value >> shift) & 0xf);
        if (nibble != 0 or started){
            started = true;
            const ch: u8 = if (nibble < 10)
                '0' + nibble
            else
                'a' + (nibble - 10);
            putc(ch);
        }
        if (shift == 0) break;
        shift -= 4; 
    }
}
fn putHexFull(value: usize) void {
    puts("0x");
    var shift: u6 = 60;
    while (true){
        const nibble: u8 = @intCast((value >> shift) & 0xf);
        const ch: u8 = if (nibble < 10)
            '0' + nibble
        else
            'a' + (nibble - 10);
        putc(ch);
        if (shift == 0) break;
        shift -= 4; 
    }
}