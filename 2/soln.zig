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

fn repeat(n: u64, k: u8) u64 {
    // std.debug.print("{} {}\n", .{n, k});

    var res: u64 = 0;

    for (0..k) |i| {
        res += n * std.math.pow(u64, 10, digits(n) * i);
    }

    return res;

    // return n * std.math.pow(u64, 10, digits(n)) + n;
}

fn isRepeating(n: u64, times: u8) bool {
    if (digits(n) % times != 0) {
        return false;
    }

    const mod = std.math.pow(u64, 10, @divFloor(digits(n) + times - 1, times));

    const rem = n % mod;

    var mutN = n;

    while (mutN > 0) {
        if (mutN % mod != rem) {
            return false;
        }

        mutN /= mod;
    }

    // std.debug.print("{} repeats n = {}\n", .{ n, times });
    return true;
}

fn isRepeatingAny(n: u64, maxTimes: u8) bool {
    var times = maxTimes;

    while (times > 1) {
        if (isRepeating(n, times)) {
            return true;
        }

        times -= 1;
    }

    return false;
}

// fn isRepeatingAny2(n: u64, maxTimes: u8) bool {
//     
// }

fn InvalidSum(range: Range, times: u8) u64 {
    // const digitCount = ;

    const n1 = range.start / std.math.pow(u64, 10, (times - 1) * @divFloor(digits(range.start) + times - 1, times));
    const n2 = range.end / std.math.pow(u64, 10, (times - 1) * @divFloor(digits(range.end) + times - 1, times));

    // const ns = [_]u64{n1, n2};
    //
    // const nSlice = if (n2 < n1) ns[0..] else ns[0..1];

    var invSum: u64 = 0;

    // for (nSlice) |start_n| {
        var n = if (n1 < n2) n1 else n2;

        // std.debug.print("{} - n = {} k = {} rep = {}\n", .{ range, n, times, repeat(n, times) });

        while (repeat(n, times) < range.start) {
            n += 1;
        }

        while (repeat(n, times) <= range.end) {
            const repNum = repeat(n, times);

            if (!isRepeatingAny(n, times - 1)) {
                invSum += repNum;

            // std.debug.print("{} - add\n", .{ repNum });

            } else {

            // std.debug.print("{}\n", .{ repNum });

            }

            n += 1;
        }
    // }

    return invSum;
}

fn InvalidSumMultiple(range: Range) u64 {
    var invSum: u64 = 0;

    var times: u8 = 2;

    while (times <= digits(range.end)) {
        invSum += InvalidSum(range, times);

        times += 1;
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
        // std.debug.print("{}\n", .{ rng });

        invSum += InvalidSum(rng, 2);

    }

    std.debug.print("Part 1 - invalid sum: {}\n", .{invSum});


    // Part 2
    var invSum2: u64 = 0;
    for (ranges) |rng| {
        // std.debug.print("{} - {}\n\n", .{ rng, InvalidSumMultiple(rng) });

        invSum2 += InvalidSumMultiple(rng);

    }

    std.debug.print("Part 2 - invalid sum: {}\n", .{invSum2});
}
