const std = @import("std");

const Range = struct { start: u64, end: u64 };

const NotFound = error{};

fn find(slice: []u8, val: u8) !usize {
    var i: usize = 0;
    while (i < slice.len) {
        const b = slice[i];

        if (b == val) {
            return i;
        }

        i += 1;
    }

    return error.NotFound;
}

fn readInput(file: std.fs.File, io: std.Io, alloc: std.mem.Allocator) ![]Range {
    var arraylist = try std.ArrayList(Range).initCapacity(alloc, 256);

    var buf: [256]u8 = undefined;
    var reader = file.reader(io, &buf);

    while (reader.interface.takeDelimiterExclusive(',')) |line| {
        const idx = try find(line, '-');

        var lastIdx = line.len - 1;
        while (lastIdx > 0 and !('0' <= line[lastIdx] and line[lastIdx] <= '9')) {
            lastIdx -= 1;
        }

        // std.debug.print("read \"{s}\"\n", .{line[0..lastIdx]});

        try arraylist.append(alloc, Range{
            .start = try std.fmt.parseInt(u64, line[0..idx], 10),
            .end = try std.fmt.parseInt(u64, line[idx + 1 .. lastIdx + 1], 10),
        });

        _ = reader.interface.takeByte() catch |err| {
            if (err == error.EndOfStream) {
                break;
            }

            std.debug.print("takebyte error \n", .{});
            return err;
        };
    } else |err| {
        switch (err) {
            // error.EndOfStream => std.debug.print("end of stream\n", .{}),

            error.ReadFailed => {
                std.debug.print("read failed \n", .{});
                return err;
            },
            error.StreamTooLong => {
                std.debug.print("stream too long \n", .{});
                return err;
            },

            else => {},
        }
    }

    return arraylist.toOwnedSlice(alloc);
}

fn digits(n: u64) u32 {
    var count: u32 = 0;

    var nRem = n;

    while (nRem > 0) {
        count += 1;
        nRem /= 10;
    }

    return count;
}

fn repeat(n: u64) u64 {
    return n * std.math.pow(u64, 10, digits(n)) + n;
}

fn InvalidSum(range: Range) u64 {
    const digitCount = digits(range.start);

    var n = range.start / std.math.pow(u64, 10, @divFloor(digitCount + 1, 2));

    std.debug.print("{} {}\n", .{ n, repeat(n) });

    var invSum: u64 = 0;

    while (repeat(n) < range.start) {
        n += 1;
    }

    while (repeat(n) <= range.end) {
        std.debug.print("{}\n", .{ repeat(n) });

        invSum += repeat(n);
        n += 1;
    }

    return invSum;
}

pub fn main() !void {
    var debugAllocator: std.heap.DebugAllocator(.{}) = .init;
    defer std.debug.assert(debugAllocator.deinit() == .ok);
    const gpa = debugAllocator.allocator();

    var threaded: std.Io.Threaded = .init_single_threaded;
    defer threaded.deinit();
    const Io = threaded.io();

    const stdin = std.fs.File.stdin();

    const ranges = try readInput(stdin, Io, gpa);
    defer gpa.free(ranges);

    // Part 1
    var invSum: u64 = 0;
    for (ranges) |rng| {
        std.debug.print("{}\n", .{ rng });

        invSum += InvalidSum(rng);

    }

    std.debug.print("invalid sum: {}\n", .{invSum});
}
