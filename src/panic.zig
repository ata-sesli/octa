const uart = @import("uart.zig");

fn halt() noreturn {
    while (true) {
        asm volatile ("wfe");
    }
}

fn simple(msg: []const u8) noreturn {
    uart.puts("\nKERNEL PANIC: ");
    uart.puts(msg);
    uart.puts("\n");
    halt();
}

pub const panic = struct {
    pub fn call(msg: []const u8, first_trace_addr: ?usize) noreturn {
        _ = first_trace_addr;
        simple(msg);
    }

    pub fn sentinelMismatch(expected: anytype, found: @TypeOf(expected)) noreturn {
        _ = found;
        simple("sentinel mismatch");
    }

    pub fn unwrapError(err: anyerror) noreturn {
        _ = err;
        simple("attempt to unwrap error");
    }

    pub fn outOfBounds(index: usize, len: usize) noreturn {
        uart.puts("\nKERNEL PANIC: index out of bounds\n");

        uart.puts("index = ");
        uart.putHex(index);
        uart.puts("\n");

        uart.puts("len   = ");
        uart.putHex(len);
        uart.puts("\n");

        halt();
    }

    pub fn startGreaterThanEnd(start: usize, end: usize) noreturn {
        uart.puts("\nKERNEL PANIC: start greater than end\n");

        uart.puts("start = ");
        uart.putHex(start);
        uart.puts("\n");

        uart.puts("end   = ");
        uart.putHex(end);
        uart.puts("\n");

        halt();
    }

    pub fn inactiveUnionField(active: anytype, accessed: @TypeOf(active)) noreturn {
        _ = accessed;
        simple("inactive union field");
    }

    pub fn sliceCastLenRemainder(src_len: usize) noreturn {
        _ = src_len;
        simple("slice cast length remainder");
    }

    pub fn reachedUnreachable() noreturn {
        simple("reached unreachable code");
    }

    pub fn unwrapNull() noreturn {
        simple("attempt to use null value");
    }

    pub fn castToNull() noreturn {
        simple("cast causes pointer to be null");
    }

    pub fn incorrectAlignment() noreturn {
        simple("incorrect alignment");
    }

    pub fn invalidErrorCode() noreturn {
        simple("invalid error code");
    }

    pub fn integerOutOfBounds() noreturn {
        simple("integer does not fit in destination type");
    }

    pub fn integerOverflow() noreturn {
        simple("integer overflow");
    }

    pub fn shlOverflow() noreturn {
        simple("left shift overflowed bits");
    }

    pub fn shrOverflow() noreturn {
        simple("right shift overflowed bits");
    }

    pub fn divideByZero() noreturn {
        simple("division by zero");
    }

    pub fn exactDivisionRemainder() noreturn {
        simple("exact division produced remainder");
    }

    pub fn integerPartOutOfBounds() noreturn {
        simple("integer part of floating point value out of bounds");
    }

    pub fn corruptSwitch() noreturn {
        simple("switch on corrupt value");
    }

    pub fn shiftRhsTooBig() noreturn {
        simple("shift amount is greater than type size");
    }

    pub fn invalidEnumValue() noreturn {
        simple("invalid enum value");
    }

    pub fn forLenMismatch() noreturn {
        simple("for loop length mismatch");
    }

    pub fn copyLenMismatch() noreturn {
        simple("copy length mismatch");
    }

    pub fn memcpyAlias() noreturn {
        simple("memcpy alias");
    }

    pub fn noreturnReturned() noreturn {
        simple("noreturn function returned");
    }
};

pub fn fatal(msg: []const u8) noreturn {
    uart.puts("\nFATAL: ");
    uart.puts(msg);
    uart.puts("\n");
    halt();
}