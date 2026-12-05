const std = @import("std");

const bench = @import("bench.zig");

const input = std.mem.trim(u8, @embedFile("day07.txt"), "\n");
const input_test = std.mem.trim(u8, @embedFile("day07_test.txt"), "\n");

fn day07(data: []const u8) !usize {
    var lines = std.mem.splitScalar(u8, data, '\n');
    var acc: usize = 0;

    var lasers: [141]u8 = std.mem.zeroes([141]u8);

    const first = lines.next() orelse unreachable;
    for (0.., first) |i, c| {
        if (c == 'S') {
            lasers[i] = '|';
            break;
        }
    }

    while (lines.next()) |line| {
        for (0.., line) |i, c| {
            // If there is a laser above us
            if (c == '^' and lasers[i] == '|') {
                acc += 1;
                lasers[i - 1] = '|';
                lasers[i + 1] = '|';
                lasers[i] = 0;
            }
        }
    }

    return acc;
}

fn day07p2(data: []const u8) !usize {
    var lines = std.mem.splitScalar(u8, data, '\n');
    var acc: usize = 0;

    var lasers: [141]usize = std.mem.zeroes([141]usize);

    const first = lines.next() orelse unreachable;
    for (0.., first) |i, c| {
        if (c == 'S') {
            lasers[i] = 1;
            break;
        }
    }

    while (lines.next()) |line| {
        for (0.., line) |i, c| {
            // If there is a laser above us
            if (c == '^' and lasers[i] >= 1) {
                lasers[i - 1] += lasers[i];
                lasers[i + 1] += lasers[i];
                lasers[i] = 0;
            }
        }
    }

    for (lasers) |l| {
        acc += l;
    }

    return acc;
}

pub fn main() !void {
    var io_threaded = std.Io.Threaded.init_single_threaded;
    const io = io_threaded.io();
    const start = std.Io.Timestamp.now(io, .awake);
    const result_p1 = try day07(input);
    const p1_time = start.durationTo(std.Io.Timestamp.now(io, .awake)).nanoseconds;
    const result_p2 = try day07p2(input);
    const p2_time = start.durationTo(std.Io.Timestamp.now(io, .awake)).nanoseconds;
    std.debug.print("day07 p1: {} in {}ns\n", .{ result_p1, p1_time });
    std.debug.print("day07 p2: {} in {}ns\n", .{ result_p2, p2_time });
    try bench.run(std.heap.page_allocator, io, "day07 p1", day07, .{input});
    try bench.run(std.heap.page_allocator, io, "day07 p2", day07p2, .{input});
}

test "day07" {
    const result = try day07(input_test);
    const expect = 21;
    std.testing.expect(result == expect) catch |err| {
        std.debug.print("got: {}, expect: {}\n", .{ result, expect });
        return err;
    };
}

test "day07p2" {
    const result = try day07p2(input_test);
    const expect = 40;
    std.testing.expect(result == expect) catch |err| {
        std.debug.print("got: {}, expect: {}\n", .{ result, expect });
        return err;
    };
}
