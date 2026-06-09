const uart = @import("uart.zig");
const memory = @import("memory.zig");
const panic_mod = @import("panic.zig");
const frame = @import("frame.zig");

const Test = enum {
    none,
    heap_ok,
    bounds_panic,
    brk_exception,
    frame_alloc,
};

const ACTIVE_TEST: Test = .frame_alloc;

pub fn run() void {
    switch (ACTIVE_TEST) {
        .none => {},
        .heap_ok => heapOk(),
        .bounds_panic => boundsPanic(),
        .brk_exception => brkException(),
        .frame_alloc => frameAlloc(),
    }
}

fn heapOk() void {
    uart.puts("[test] heap_ok\n");

    const a = memory.allocate(2, 16) orelse panic_mod.fatal("alloc a failed");
    a[0] = 'O';
    a[1] = 'K';

    uart.puts("a contents = ");
    uart.putc(a[0]);
    uart.putc(a[1]);
    uart.puts("\n");
}

fn boundsPanic() void {
    uart.puts("[test] bounds_panic\n");

    const a = memory.allocate(2, 16) orelse panic_mod.fatal("alloc a failed");
    uart.puts("a.len = ");
    uart.putHex(a.len);
    uart.puts("\n");

    uart.puts("before bad write\n");
    const index: usize = 2;
    a[index] = 0;
    uart.puts("after bad write\n");
}

fn brkException() void {
    uart.puts("[test] brk_exception\n");
    uart.puts("triggering BRK\n");
    asm volatile ("brk #0");
    uart.puts("after BRK\n");
}
fn frameAlloc() void {
    uart.puts("[test] frame_alloc\n");
    uart.puts("free before = ");
    uart.putHex(frame.freeCount());
    uart.puts("\n");
    const first = frame.alloc();
    const second = frame.alloc();
    uart.puts("first  = ");
    uart.putHex(first);
    uart.puts("\n");
    uart.puts("second = ");
    uart.putHex(second);
    uart.puts("\n");
    uart.puts("free after 2 allocs = ");
    uart.putHex(frame.freeCount());
    uart.puts("\n");
    frame.free(first);
    uart.puts("freed first\n");
    uart.puts("free after freeing first = ");
    uart.putHex(frame.freeCount());
    uart.puts("\n");
    const third = frame.alloc();
    uart.puts("third  = ");
    uart.putHex(third);
    uart.puts("\n");
    uart.puts("free after third = ");
    uart.putHex(frame.freeCount());
    uart.puts("\n");    
}