const std = @import("std");

const Direction = enum { Left, Right };

const Rotation = struct { Dir: Direction, Dist: i32 };

fn readInput(file: std.fs.File, io: std.Io, alloc: std.mem.Allocator) ![]Rotation {
    var arraylist = try std.ArrayList(Rotation).initCapacity(alloc, 256);

    var buf: [256]u8 = undefined;
    var reader = file.reader(io, &buf);

    while (reader.interface.takeDelimiterExclusive('\n')) |line| {
        // std.debug.print("read {s}\n", .{line});

        try arraylist.append(alloc, Rotation{
            .Dir = if (line[0] == 'L') Direction.Left else Direction.Right,
            .Dist = try std.fmt.parseInt(i32, line[1..], 10),
        });

        _ = reader.interface.takeByte() catch |err| {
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

pub fn main() !void {
    // Set up allocator.
    var debug_allocator: std.heap.DebugAllocator(.{}) = .init;
    defer std.debug.assert(debug_allocator.deinit() == .ok);
    const gpa = debug_allocator.allocator();

    var threaded: std.Io.Threaded = .init(gpa);
    defer threaded.deinit();
    const Io = threaded.io();

    const stdin = std.fs.File.stdin();

    const rotations = try readInput(stdin, Io, gpa);
    defer gpa.free(rotations);

    // Part 1
    var zero_count = @as(i32, @intCast(0));
    var dial_pos = @as(i32, @intCast(50));
    for (rotations) |rot| {
        // std.debug.print("{}\n", .{rot});

        dial_pos = @mod(dial_pos + if (rot.Dir == Direction.Left) -rot.Dist else rot.Dist, 100);

        if (dial_pos == 0) {
            zero_count += 1;
        }
    }

    std.debug.print("Part 1 - zero count: {}\n", .{zero_count});

    // Part 2
    zero_count = @as(i32, @intCast(0));
    dial_pos = @as(i32, @intCast(50));
    for (rotations) |rot| {
        std.debug.print("{} {} {}\n", .{rot, dial_pos, zero_count});

        const next_dial_pos = @mod(dial_pos + if (rot.Dir == Direction.Left) -rot.Dist else rot.Dist, 100);

        zero_count += @divFloor(rot.Dist, 100);

        if (next_dial_pos == 0 or
            (rot.Dir == Direction.Left and dial_pos != 0 and next_dial_pos > dial_pos) or
            (rot.Dir == Direction.Right and dial_pos != 0 and next_dial_pos < dial_pos) 
        )
        {
            zero_count += 1;
        }

        dial_pos = next_dial_pos;
    }

    std.debug.print("Part 2 - zero count: {}\n", .{zero_count});
}
