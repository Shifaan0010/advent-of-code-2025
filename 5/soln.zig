const std = @import("std");

const Range = struct {
    start: u64,
    end: u64,
};

const Inputs = struct {
    FreshRanges: []Range,
    Ids: []u64,
};

fn swap(T: type, a: *T, b: *T) void {
    const temp = b.*;
    b.* = a.*;
    a.* = temp;
}

fn sortRanges(ranges: []Range) void {
    if (ranges.len == 0) {
        return;
    }

    const pivot = ranges[0].start;

    var leftIdx: usize = 1;
    var rightIdx: usize = ranges.len - 1;

    // std.debug.print("unpartitioned: {any}\n", .{ranges});

    while (leftIdx <= rightIdx) {
        if (ranges[leftIdx].start < pivot) {
            leftIdx += 1;
        } else if (ranges[rightIdx].start >= pivot) {
            rightIdx -= 1;
        } else {
            swap(Range, &ranges[leftIdx], &ranges[rightIdx]);

            leftIdx += 1;
            rightIdx -= 1;
        }
    }

    swap(Range, &ranges[0], &ranges[leftIdx - 1]);

    // std.debug.print("partitioned: {any}\n", .{ranges});

    sortRanges(ranges[0 .. leftIdx - 1]);
    sortRanges(ranges[leftIdx..]);
}

fn readInput(file: std.fs.File, io: std.Io, alloc: std.mem.Allocator) !Inputs {
    var ranges = try std.ArrayList(Range).initCapacity(alloc, 256);
    var ids = try std.ArrayList(u64).initCapacity(alloc, 256);

    var buf: [256]u8 = undefined;
    var reader = file.reader(io, &buf);

    const states = enum {
        ReadingRangeStart,
        ReadingRangeEnd,
        ReadingId,
    };

    var state = states.ReadingRangeStart;

    var range: Range = undefined;
    var n: u64 = 0;

    while (true) {
        const ch = reader.interface.takeByte() catch |err| {
            if (err == error.EndOfStream) {
                break;
            }

            return err;
        };

        switch (ch) {
            '-' => {
                range.start = n;
                state = states.ReadingRangeEnd;
                n = 0;
            },
            '\n' => {
                if (state == states.ReadingRangeStart) {
                    state = states.ReadingId;
                } else if (state == states.ReadingRangeEnd) {
                    range.end = n;

                    try ranges.append(alloc, range);

                    state = states.ReadingRangeStart;
                } else {
                    if (n != 0) {
                        try ids.append(alloc, n);
                    }
                }

                n = 0;
            },
            else => {
                if (!('0' <= ch and ch <= '9')) {
                    return error.InvalidInput;
                }

                n = 10 * n + ch - '0';
            },
        }
    }

    return Inputs{
        .FreshRanges = try ranges.toOwnedSlice(alloc),
        .Ids = try ids.toOwnedSlice(alloc),
    };
}

fn nextMergedRange(sortedRanges: []Range, nextRangeIdx: usize) ?struct { Range, usize } {
    if (nextRangeIdx >= sortedRanges.len) {
        return null;
    }

    var rangeIdx = nextRangeIdx;

    var range = sortedRanges[rangeIdx];
    rangeIdx += 1;
    while (rangeIdx < sortedRanges.len and sortedRanges[rangeIdx].start <= range.end) {
        if (sortedRanges[rangeIdx].end > range.end) {
            range.end = sortedRanges[rangeIdx].end;
        }

        rangeIdx += 1;
    }

    return .{ range, rangeIdx };
}

fn part1(sortedRanges: []Range, sortedIds: []u64) u32 {
    var freshCount: u32 = 0;

    var nextRange = nextMergedRange(sortedRanges, 0);

    if (nextRange == null) {
        return freshCount;
    }

    var range = nextRange.?.@"0";
    var nextRangeIdx = nextRange.?.@"1";

    for (sortedIds) |id| {
        while (id > range.end) {
            nextRange = nextMergedRange(sortedRanges, nextRangeIdx);

            if (nextRange == null) {
                return freshCount;
            }

            range = nextRange.?.@"0";
            nextRangeIdx = nextRange.?.@"1";
        }

        if (id >= range.start and id <= range.end) {
            freshCount += 1;
        }
    }

    return freshCount;
}

fn part2(sortedRanges: []Range) u64 {
    var freshCount: u64 = 0;

    var range: Range = undefined;
    var nextRangeIdx: usize = 0;

    while (true) {
        var nextRange = nextMergedRange(sortedRanges, nextRangeIdx);

        if (nextRange == null) {
            return freshCount;
        }

        range = nextRange.?.@"0";
        nextRangeIdx = nextRange.?.@"1";

        freshCount += range.end - range.start + 1;
    }

    return freshCount;
}

pub fn main() !void {
    var debugAllocator = std.heap.DebugAllocator(.{}).init;
    const gpa = debugAllocator.allocator();

    var threaded = std.Io.Threaded.init_single_threaded;
    defer threaded.deinit();

    const Io = threaded.io();

    var input = try readInput(std.fs.File.stdin(), Io, gpa);
    // std.debug.print("{}\n", .{input});

    sortRanges(input.FreshRanges);
    std.sort.heap(u64, input.Ids, {}, std.sort.asc(u64));

    const count = part1(input.FreshRanges, input.Ids);
    std.debug.print("Part 1: {}\n", .{count});

    const count2 = part2(input.FreshRanges);
    std.debug.print("Part 2: {}\n", .{count2});

    // var r = [_]Range{
    //     .{ .start = 1, .end = 0 },
    //     .{ .start = 8, .end = 0 },
    //     .{ .start = 5, .end = 0 },
    //     .{ .start = 4, .end = 0 },
    //     .{ .start = 6, .end = 0 },
    //     .{ .start = 9, .end = 0 },
    //     .{ .start = 0, .end = 0 },
    //     .{ .start = 2, .end = 0 },
    // };
    // sortRanges(&r);
    // std.debug.print("{any}\n", .{r});
}
