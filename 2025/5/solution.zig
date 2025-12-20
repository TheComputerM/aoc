const std = @import("std");

const Range = struct {
    start: u64,
    end: u64,
    fn lessThanFn(_: void, a: Range, b: Range) bool {
        return a.start < b.start;
    }

    fn order(context: u64, item: Range) std.math.Order {
        if (context < item.start) return .lt;
        if (context > item.end) return .gt;
        return .eq;
    }

    fn merge(allocator: std.mem.Allocator, ranges: std.ArrayList(Range)) !std.ArrayList(Range) {
        std.mem.sort(Range, ranges.items, {}, Range.lessThanFn);

        var output = std.ArrayList(Range).empty;
        try output.append(allocator, ranges.items[0]);

        for (1..ranges.items.len) |i| {
            if (output.getLast().end >= ranges.items[i].start) {
                output.items[output.items.len - 1].end = @max(output.getLast().end, ranges.items[i].end);
            } else {
                try output.append(allocator, ranges.items[i]);
            }
        }

        return output;
    }
};

fn part_one(ranges: []const Range, ingredients: []const u64) u64 {
    var output: u64 = 0;
    for (ingredients) |i| {
        if (std.sort.binarySearch(Range, ranges, i, Range.order)) |_| {
            output += 1;
        }
    }
    return output;
}

fn part_two(ranges: []const Range) u64 {
    var output: u64 = 0;
    for (ranges) |r| {
        output += r.end - r.start + 1;
    }
    return output;
}

pub fn main() !void {
    var stdin_buffer: [512]u8 = undefined;
    var stdin_reader = std.fs.File.stdin().reader(&stdin_buffer);
    const stdin = &stdin_reader.interface;

    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    var ranges = std.ArrayList(Range).empty;
    var ingredients = std.ArrayList(u64).empty;

    while (true) {
        const line = (try stdin.takeDelimiter('\n')) orelse break;
        if (line.len == 0) break;
        var it = std.mem.splitScalar(u8, line, '-');
        try ranges.append(allocator, Range{
            .start = try std.fmt.parseInt(u64, it.next().?, 10),
            .end = try std.fmt.parseInt(u64, it.next().?, 10),
        });
    }
    while (true) {
        const line = (try stdin.takeDelimiter('\n')) orelse break;
        if (line.len == 0) break;
        try ingredients.append(allocator, try std.fmt.parseInt(u64, line, 10));
    }

    const merged = try Range.merge(allocator, ranges);
    ranges.deinit(allocator);

    std.debug.print("Part 1: {}\n", .{part_one(merged.items, ingredients.items)});
    std.debug.print("Part 2: {}\n", .{part_two(merged.items)});
}
