const std = @import("std");

const Present = struct { shape: [3][3]bool };

const Region = struct {
    width: u8,
    length: u8,
    presents: [6]u8,
};

pub fn main() !void {
    var stdin_buffer: [512]u8 = undefined;
    var stdin_reader = std.fs.File.stdin().reader(&stdin_buffer);
    const stdin = &stdin_reader.interface;

    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    var presents: [6]Present = undefined;

    for (0..6) |p| {
        _ = try stdin.discardDelimiterInclusive('\n');
        for (0..3) |i| {
            const line = try stdin.takeDelimiterInclusive('\n');
            for (0..3) |j| {
                presents[p].shape[i][j] = line[j] == '#';
            }
        }
        _ = try stdin.discardDelimiterInclusive('\n');
    }

    var regions = std.ArrayList(Region).empty;

    while (true) {
        const line = (try stdin.takeDelimiter('\n')) orelse break;
        if (line.len == 0) break;
        var it = std.mem.splitSequence(u8, line, ": ");
        var it1 = std.mem.splitScalar(u8, it.next().?, 'x');
        var region = Region{
            .width = try std.fmt.parseInt(u8, it1.next().?, 10),
            .length = try std.fmt.parseInt(u8, it1.next().?, 10),
            .presents = undefined,
        };
        var it2 = std.mem.splitScalar(u8, it.next().?, ' ');
        for (0..6) |i| {
            region.presents[i] = try std.fmt.parseInt(u8, it2.next().?, 10);
        }
        try regions.append(allocator, region);
    }

    var output: u64 = 0;
    for (regions.items) |region| {
        var total_presents: u64 = 0;
        for (region.presents) |p| {
            total_presents += p;
        }
        const area: u64 = @as(u64, region.width) * region.length;
        if (total_presents * 9 <= area) {
            output += 1;
        }
    }
    std.debug.print("Part 1: {}", .{output});
}
