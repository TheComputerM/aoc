const std = @import("std");

const State = struct {
    output: u64 = 0,
    solution: *const fn (*State, u64) void,

    fn run(self: *State, num: u64) void {
        self.solution(self, num);
    }
};

fn solution_one(state: *State, num: u64) void {
    const length = std.math.log10(num) + 1;
    if (@mod(length, 2) == 1) return;

    const _temp = std.math.pow(u64, 10, length / 2);
    const first_half = @divFloor(num, _temp);
    const second_half = @rem(num, _temp);
    if (first_half != second_half) return;

    state.output += num;
}

fn solution_two(state: *State, num: u64) void {
    var buf: [64]u8 = undefined;
    const id = std.fmt.bufPrint(&buf, "{}", .{num}) catch {
        std.debug.panic("Cannot bufPrint", .{});
    };

    for (1..id.len) |seq_len| {
        if (@mod(id.len, seq_len) != 0) continue;

        var invalid = true;

        for (0..@divFloor(id.len, seq_len) - 1) |seq_index| {
            const current = id[seq_index * seq_len .. (seq_index + 1) * seq_len];
            const next = id[(seq_index + 1) * seq_len .. (seq_index + 2) * seq_len];
            if (!std.mem.eql(u8, current, next)) {
                invalid = false;
                break;
            }
        }

        if (invalid) {
            state.output += num;
            return;
        }
    }
}

pub fn main() !void {
    var stdin_buffer: [512]u8 = undefined;
    var stdin_reader = std.fs.File.stdin().reader(&stdin_buffer);
    const stdin = &stdin_reader.interface;

    var part_one = State{ .solution = solution_one };
    var part_two = State{ .solution = solution_two };

    while (true) {
        const line = (try stdin.takeDelimiter(',')) orelse break;
        if (line.len == 0) break;

        var it = std.mem.splitScalar(u8, line, '-');
        const start = try std.fmt.parseInt(u64, it.next().?, 10);
        const end = try std.fmt.parseInt(u64, it.next().?, 10);

        for (start..end + 1) |num| {
            part_one.run(num);
            part_two.run(num);
        }
    }
    std.debug.print("Part 1: {}\n", .{part_one.output});
    std.debug.print("Part 2: {}\n", .{part_two.output});
}
