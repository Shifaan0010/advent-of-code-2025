const std = @import("std");

const Range = struct {
    start: u32,
    end: u32,
};

const Inputs = struct {
    FreshRanges: []Range,
    Ids: []u32,
};

fn readInput(file: std.fs.File, io: std.Io, alloc: std.mem.Allocator) Inputs {
    var ranges = try std.ArrayList(Range).initCapacity(alloc, 256);
    var ids = try std.ArrayList(u32).initCapacity(alloc, 256);

    var buf: [256]u8 = undefined;
    var reader = file.reader(io, &buf);

    const states = enum {
        ReadingRangeStart,
        ReadingRangeEnd,
        ReadingId,
    };

    var state = states.ReadingRangeStart;

    while (reader.interface.takeByte()) |ch| {
        switch (ch) {
            '-' => {},
            '\n' => {},
            _ => {
                if (! ('0' <= ch and ch <= '9')) {
                    return error{};
                }


            }
        }
    }

    return Inputs {
        .FreshRanges = ranges.toOwnedSlice(alloc),
        .Ids = ids.toOwnedSlice(alloc),
    };
}

pub fn main() void {
    var debugAllocator = std.heap.DebugAllocator(.{}).init;
    const gpa = debugAllocator.allocator();

    var threaded = std.Io.Threaded.init_single_threaded;
    defer threaded.deinit();

    const Io = threaded.io();

    const input = readInput(std.fs.File.stdin(), Io, gpa);
}
