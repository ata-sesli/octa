const uart = @import("uart.zig");
extern var __kernel_end: u8;

const HEAP_END: usize = 0x4010_0000;

var heap_start: usize = 0;
var heap_next: usize = 0;
var heap_end: usize = HEAP_END;

fn alignForward(value: usize, alignment: usize) usize {
    return (value + alignment - 1) & ~(alignment - 1);
}
pub fn init() void {
    heap_start = alignForward(@intFromPtr(&__kernel_end),16);
    heap_next = heap_start;
}
pub fn allocate(size: usize, alignment: usize) ?[]u8 {
    const start = alignForward(heap_next, alignment);
    if (start > heap_end) {
        return null;
    }

    if (size > heap_end - start) {
        return null;
    }

    const end = start + size;
    heap_next = end;
    const ptr: [*]u8 = @ptrFromInt(start);
    return ptr[0..size];
}

pub fn dump() void {
    uart.puts("heap_start = ");
    uart.putHex(heap_start);
    uart.puts("\n");
    uart.puts("heap_next  = ");
    uart.putHex(heap_next);
    uart.puts("\n");
    uart.puts("heap_end   = ");
    uart.putHex(heap_end);
    uart.puts("\n");
}
pub fn fill(ptr: [*]u8, len: usize, value: u8) void {
    var i: usize = 0;
    while (i < len) : (i += 1) {
        ptr[i] = value;
    }
}
pub fn zero(ptr: [*]u8, len: usize) void {
    fill(ptr,len,0);
}
pub fn copy(dst: [*]u8, src: [*]const u8, len: usize) void {
    var i: usize = 0;
    while (i < len) : (i += 1) {
        dst[i] = src[i];
    }
}
pub fn reset() void {
    heap_next = heap_start;
}
pub fn currentEnd() usize {
    return heap_next;
}
pub fn heapStart() usize {
    return heap_start;
}
pub fn heapEnd() usize {
    return heap_end;
}