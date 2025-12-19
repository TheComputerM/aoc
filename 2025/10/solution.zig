const std = @import("std");

const Machine = struct {
    length: u8,

    joltage: []u16,
    target: std.bit_set.IntegerBitSet(16),
    buttons: []std.bit_set.IntegerBitSet(16),

    fn part_one(self: *const Machine, allocator: std.mem.Allocator) !u16 {
        var visited = try std.ArrayList(bool).initCapacity(allocator, std.math.pow(usize, 2, self.length));
        defer visited.deinit(allocator);
        visited.expandToCapacity();
        @memset(visited.items, false);

        const QueueItem = struct {
            state: std.bit_set.IntegerBitSet(16),
            presses: u16,
            const Self = @This();
            fn compare(_: void, a: Self, b: Self) std.math.Order {
                return std.math.order(a.presses, b.presses);
            }
        };

        var queue = std.PriorityQueue(QueueItem, void, QueueItem.compare).init(allocator, undefined);
        defer queue.deinit();
        try queue.add(QueueItem{
            .state = std.bit_set.IntegerBitSet(16).initEmpty(),
            .presses = 0,
        });
        visited.items[0] = true;

        while (queue.removeOrNull()) |item| {
            if (item.state.mask == self.target.mask) {
                return item.presses;
            }
            for (self.buttons) |button| {
                const next_state = item.state.xorWith(button);
                if (!visited.items[next_state.mask]) {
                    visited.items[next_state.mask] = true;
                    try queue.add(QueueItem{
                        .state = next_state,
                        .presses = item.presses + 1,
                    });
                }
            }
        }

        return error.CantReachTarget;
    }

    fn part_two(self: *const Machine, allocator: std.mem.Allocator, button_index: usize, presses: []u16) !u16 {
        const current_joltage = try allocator.alloc(u16, self.length);
        defer allocator.free(current_joltage);
        @memset(current_joltage, 0);
        for (presses, 0..) |times, i| {
            for (0..self.length) |j| {
                if (self.buttons[i].isSet(j)) {
                    current_joltage[j] += times;
                }
            }
        }

        if (button_index == self.buttons.len) {
            if (std.mem.eql(u16, current_joltage, self.joltage)) {
                var output: u16 = 0;
                for (presses) |times| {
                    output += times;
                }
                return output;
            }
            return std.math.maxInt(u16);
        }

        var output: u16 = std.math.maxInt(u16);

        main: while (true) {
            output = @min(output, try part_two(self, allocator, button_index + 1, presses));
            for (0..self.length) |j| {
                if (self.buttons[button_index].isSet(j)) {
                    if (current_joltage[j] + 1 > self.joltage[j]) {
                        presses[button_index] = 0;
                        break :main;
                    } else {
                        current_joltage[j] += 1;
                    }
                }
            }
            presses[button_index] += 1;
        }

        return output;
    }
};

pub fn main() !void {
    var stdin_buffer: [512]u8 = undefined;
    var stdin_reader = std.fs.File.stdin().reader(&stdin_buffer);
    const stdin = &stdin_reader.interface;

    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    var machines = std.ArrayList(Machine).empty;

    while (true) {
        const line = (try stdin.takeDelimiter('\n')) orelse break;
        if (line.len == 0) break;

        var joltage = std.ArrayList(u16).empty;
        var target = std.bit_set.IntegerBitSet(16).initEmpty();
        var buttons = std.ArrayList(std.bit_set.IntegerBitSet(16)).empty;

        var it = std.mem.splitScalar(u8, line, ' ');
        while (it.next()) |data| {
            switch (data[0]) {
                '[' => {
                    for (1..data.len - 1) |i| {
                        if (data[i] == '#') target.set(i - 1);
                    }
                },
                '(' => {
                    var button = std.bit_set.IntegerBitSet(16).initEmpty();
                    var button_it = std.mem.splitScalar(u8, data[1 .. data.len - 1], ',');
                    while (button_it.next()) |num_str| {
                        const num = try std.fmt.parseInt(u8, num_str, 10);
                        button.set(num);
                    }
                    try buttons.append(allocator, button);
                },
                '{' => {
                    var joltage_it = std.mem.splitScalar(u8, data[1 .. data.len - 1], ',');
                    while (joltage_it.next()) |j| {
                        try joltage.append(allocator, try std.fmt.parseInt(u16, j, 10));
                    }
                },
                else => unreachable,
            }
        }
        try machines.append(allocator, Machine{
            .length = @truncate(joltage.items.len),
            .joltage = try joltage.toOwnedSlice(allocator),
            .target = target,
            .buttons = try buttons.toOwnedSlice(allocator),
        });
    }

    // var solution_one: u16 = 0;
    var solution_two: u16 = 0;

    for (machines.items) |machine| {
        // solution_one += try machine.part_one(allocator);

        const presses = try allocator.alloc(u16, machine.buttons.len);
        @memset(presses, 0);
        solution_two += try machine.part_two(allocator, 0, presses);
        allocator.free(presses);
    }

    // std.debug.print("Part 1: {d}\n", .{solution_one});

    // takes a lot of time
    std.debug.print("Part 2: {d}\n", .{solution_two});
}
