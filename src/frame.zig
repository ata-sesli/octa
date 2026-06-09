const uart = @import("uart.zig");
const memory = @import("memory.zig");
const panic_mod = @import("panic.zig");

pub const FRAME_SIZE: usize = 4096;

var ram_start: usize = 0;
var ram_end: usize = 0;
var total_frames: usize = 0;
var bitmap: [*]u8 = undefined;
var bitmap_len: usize = 0;

fn alignDown(value: usize, alignment: usize) usize {
    return value & ~(alignment - 1);
}
fn alignUp(value: usize, alignment: usize) usize {
    return (value + alignment - 1) & ~(alignment - 1);
}
fn frameToAddress(index: usize) usize {
    return ram_start + index * FRAME_SIZE;
}
fn addrToFrame(addr: usize) usize {
    return (addr - ram_start) / FRAME_SIZE;
}
fn bitmapByte(index: usize) usize {
    return index / 8;
}
fn bitmapMask(index: usize) u8 {
    const shift: u3 = @intCast(index % 8);
    return @as(u8, 1) << shift;
}
fn isUsed(index: usize) bool {
    return (bitmap[bitmapByte(index)] & bitmapMask(index)) != 0;
}
fn markUsed(index: usize) void {
    bitmap[bitmapByte(index)] |= bitmapMask(index);
}
fn markFree(index: usize) void {
    bitmap[bitmapByte(index)] &= ~bitmapMask(index);
}
fn markRangeUsed(start_addr: usize, end_addr: usize) void {
    const start = alignDown(start_addr, FRAME_SIZE);
    const end = alignUp(end_addr,FRAME_SIZE);
    
    var addr = start;
    while (addr < end) : (addr += FRAME_SIZE){
        if (addr < ram_start or addr >= ram_end) {
            continue;
        }
        const index = addrToFrame(addr);
        markUsed(index);
    }
}
pub fn init(start: usize, end: usize) void {
    ram_start = alignUp(start, FRAME_SIZE);
    ram_end = alignDown(end, FRAME_SIZE);
    if (ram_end <= ram_start) {
        panic_mod.fatal("invalid RAM range");
    }
    total_frames = (ram_end - ram_start) / FRAME_SIZE;
    bitmap_len = alignUp(total_frames, 8) / 8;
    const storage = memory.allocate(bitmap_len, FRAME_SIZE) orelse {
        panic_mod.fatal("frame bitmap allocation failed");
    };
    bitmap = storage.ptr;
    memory.zero(bitmap, bitmap_len);
    // For now, reserve the whole early bump heap region.
    // This keeps the early bump allocator and the frame allocator from
    // accidentally owning the same memory.
    markRangeUsed(ram_start, memory.heapEnd());
}
pub fn alloc() usize {
    for (0..total_frames) |i| {
        if (!isUsed(i)) {
            markUsed(i);
            return ram_start + i * FRAME_SIZE;
        }
    }
    panic_mod.fatal("out of physical frames");
}
pub fn free(addr: usize) void {
    if (addr % FRAME_SIZE != 0) {
        panic_mod.fatal("freeing non-frame (not aligned) address");
    }
    if (addr < ram_start or addr >= ram_end) {
        panic_mod.fatal("freeing invalid address");
    }
    const index = addrToFrame(addr);
    if (!isUsed(index)) {
        panic_mod.fatal("freeing unused address");
    }
    markFree(index);
}
pub fn usedCount() usize {
    var count: usize = 0;
    var index: usize = 0;

    while (index < total_frames) : (index += 1) {
        if (isUsed(index)) {
            count += 1;
        }
    }

    return count;
}

pub fn freeCount() usize {
    return total_frames - usedCount();
}
pub fn dump() void {
    uart.puts("frame allocator:\n");
    uart.puts("ram_start    = ");
    uart.putHex(ram_start);
    uart.puts("\n");
    uart.puts("ram_end      = ");
    uart.putHex(ram_end);
    uart.puts("\n");
    uart.puts("total_frames = ");
    uart.putHex(total_frames);
    uart.puts("\n");
    uart.puts("used_frames  = ");
    uart.putHex(usedCount());
    uart.puts("\n");
    uart.puts("free_frames  = ");
    uart.putHex(freeCount());
    uart.puts("\n");
    uart.puts("bitmap       = ");
    uart.putHex(@intFromPtr(bitmap));
    uart.puts("\n");
    uart.puts("bitmap_len   = ");
    uart.putHex(bitmap_len);
    uart.puts("\n");
}