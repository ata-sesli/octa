const uart = @import("uart.zig");

const FDT_MAGIC: u32 = 0xd00dfeed;
const FDT_BEGIN_NODE: u32 = 1;
const FDT_END_NODE: u32 = 2;
const FDT_PROP: u32 = 3;
const FDT_NOP: u32 = 4;
const FDT_END: u32 = 9;

fn readBe32(base: [*]const u8, offset: usize) u32 {
    return (@as(u32, base[offset + 0]) << 24) |
        (@as(u32, base[offset + 1]) << 16) |
        (@as(u32, base[offset + 2]) << 8) |
        (@as(u32, base[offset + 3]) << 0);
}
fn align4(value: usize) usize {
    return (value + 3) & ~@as(usize, 3);
}
fn cstrLen(base: [*]const u8, offset: usize, limit: usize) usize {
    var len: usize = 0;
    while (offset + len < limit) : (len += 1) {
        if (base[offset + len] == 0) {
            return len;
        }
    }
    return 0;
}
fn strEqBytes(a: []const u8, b: []const u8) bool {
    if (a.len != b.len) return false;
    var i: usize = 0;
    while (i < a.len) : (i += 1) {
        if (a[i] != b[i]) return false;
    }
    return true;
}

fn cstrEq(base: [*]const u8, offset: usize, expected: []const u8) bool {
    var i: usize = 0;
    while (i < expected.len) : (i += 1) {
        if (base[offset + i] != expected[i]) return false;
    }
    return base[offset + expected.len] == 0;
}
fn nodeNameIsMemory(name: []const u8) bool {
    const prefix = "memory@";
    if (strEqBytes(name, "memory")) return true;
    if (name.len < prefix.len) return false;

    var i: usize = 0;
    while (i < prefix.len) : (i += 1) {
        if (name[i] != prefix[i]) return false;
    }
    return true;
}
pub fn dumpHeader(dtb_addr: usize) void {
    const base: [*]const u8 = @ptrFromInt(dtb_addr);
    const magic = readBe32(base, 0);
    const totalsize = readBe32(base, 4);
    const off_dt_struct = readBe32(base, 8);
    const off_dt_strings = readBe32(base, 12);
    const version = readBe32(base, 20);

    uart.puts("FDT header:\n");
    uart.puts("magic         = ");
    uart.putHex(magic);
    uart.puts("\n");
    uart.puts("totalsize     = ");
    uart.putHex(totalsize);
    uart.puts("\n");
    uart.puts("off_struct    = ");
    uart.putHex(off_dt_struct);
    uart.puts("\n");
    uart.puts("off_strings   = ");
    uart.putHex(off_dt_strings);
    uart.puts("\n");
    uart.puts("version       = ");
    uart.putHex(version);
    uart.puts("\n");
    if (magic == FDT_MAGIC) {
        uart.puts("FDT magic OK\n");
    } else {
        uart.puts("FDT magic BAD\n");
    }
}
pub fn findMemory(dtb_addr: usize, start_out: *usize, size_out: *usize) bool {
    const base: [*]const u8 = @ptrFromInt(dtb_addr);

    const magic = readBe32(base, 0);
    if (magic != FDT_MAGIC) return false;

    const totalsize: usize = readBe32(base, 4);
    const off_dt_struct: usize = readBe32(base, 8);
    const off_dt_strings: usize = readBe32(base, 12);

    var offset = off_dt_struct;
    var depth: usize = 0;
    var in_memory_node: bool = false;

    while (true) {
        if (offset + 4 > totalsize) {
            uart.puts("FDT walked past totalsize\n");
            return false;
        }
        const token = readBe32(base, offset);
        offset += 4;

        switch (token) {
            FDT_BEGIN_NODE => {
                const name_offset = offset;
                const name_len = cstrLen(base, name_offset, totalsize);
                if (name_len == 0 and base[name_offset] != 0) {
                    uart.puts("FDT bad node name\n");
                    return false;
                }
                const name = base[name_offset .. name_offset + name_len];

                offset = align4(offset + name_len + 1);
                if (offset > totalsize) {
                    uart.puts("FDT node offset outside totalsize\n");
                    return false;
                }
                depth += 1;

                if ((depth == 2) and nodeNameIsMemory(name)) {
                    in_memory_node = true;
                }
            },
            FDT_END_NODE => {
                if (in_memory_node and depth == 2) {
                    in_memory_node = false;
                }
                if (depth == 0) return false;
                depth -= 1;
            },
            FDT_PROP => {
                if (offset + 8 > totalsize) {
                    uart.puts("FDT prop header outside totalsize\n");
                    return false;
                }
                const len = readBe32(base, offset);
                offset += 4;

                const name_offset = readBe32(base, offset);
                offset += 4;

                const value_offset = offset;
                offset = align4(offset + len);

                if (offset > totalsize) {
                    uart.puts("FDT prop value outside totalsize\n");
                    return false;
                }

                const prop_name_addr = off_dt_strings + name_offset;
                if (prop_name_addr > totalsize) {
                    uart.puts("FDT prop name outside totalsize\n");
                    return false;
                }
                if (in_memory_node) {
                    uart.puts("FDT memory prop: ");
                    const prop_len = cstrLen(base, prop_name_addr, totalsize);
                    if (prop_len == 0 and base[prop_name_addr] != 0) {
                        uart.puts("bad prop name\n");
                        return false;
                    }
                    uart.puts(base[prop_name_addr .. prop_name_addr + prop_len]);
                    uart.puts("\n");
                }
                if (in_memory_node and cstrEq(base, prop_name_addr, "reg")) {
                    if (len < 16) return false;

                    const addr_hi = readBe32(base, value_offset + 0);
                    const addr_lo = readBe32(base, value_offset + 4);
                    const size_hi = readBe32(base, value_offset + 8);
                    const size_lo = readBe32(base, value_offset + 12);

                    const addr = (@as(usize, addr_hi) << 32) | @as(usize, addr_lo);
                    const size = (@as(usize, size_hi) << 32) | @as(usize, size_lo);
                    start_out.* = addr;
                    size_out.* = size;
                    return true;
                }
            },
            FDT_NOP => {},
            FDT_END => {
                return false;
            },
            else => {
                uart.puts("FDT unknown token: ");
                uart.putHex(token);
                uart.puts("\n");
                return false;
            },
        }
    }
}
