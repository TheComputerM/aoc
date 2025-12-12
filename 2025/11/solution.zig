const std = @import("std");

fn device_to_code(device: []const u8) u32 {
    std.debug.assert(device.len == 3);
    return (@as(u32, device[0])) | (@as(u32, device[1]) << 8) | (@as(u32, device[2]) << 16);
}

const Devices = struct {
    const you = device_to_code("you");
    const output = device_to_code("out");
    const svr = device_to_code("svr");
    const dac = device_to_code("dac");
    const fft = device_to_code("fft");
};

const DFS = struct {
    allocator: std.mem.Allocator,
    grid: *std.AutoHashMap(u32, []u32),

    visited: ?std.AutoHashMap(u32, u64),

    fn call(self: *DFS, start: u32, target: u32) !u64 {
        self.visited = std.AutoHashMap(u32, u64).init(self.allocator);
        return try self._call(start, target);
    }

    fn _call(self: *DFS, node: u32, target: u32) !u64 {
        if (node == target) return 1;

        if (self.visited.?.get(node)) |cached| {
            return cached;
        }

        var output: u64 = 0;
        if (self.grid.get(node)) |connections| {
            for (connections) |connected| {
                output += try self._call(connected, target);
            }
        }
        try self.visited.?.put(node, output);

        return output;
    }
};

fn part_one(dfs: *DFS) !void {
    std.debug.print("Part 1: {d}\n", .{try dfs.call(Devices.you, Devices.output)});
}

fn part_two(dfs: *DFS) !void {
    const svr_to_fft = try dfs.call(Devices.svr, Devices.fft);
    const fft_to_dac = try dfs.call(Devices.fft, Devices.dac);
    const dac_to_out = try dfs.call(Devices.dac, Devices.output);
    const a = svr_to_fft * fft_to_dac * dac_to_out;

    const svr_to_dac = try dfs.call(Devices.svr, Devices.dac);
    const dac_to_fft = try dfs.call(Devices.dac, Devices.fft);
    const fft_to_out = try dfs.call(Devices.fft, Devices.output);
    const b = svr_to_dac * dac_to_fft * fft_to_out;
    std.debug.print("Part 2: {d}\n", .{a + b});
}

pub fn main() !void {
    var stdin_buffer: [512]u8 = undefined;
    var stdin_reader = std.fs.File.stdin().reader(&stdin_buffer);
    const stdin = &stdin_reader.interface;

    var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
    defer arena.deinit();
    const allocator = arena.allocator();

    var grid = std.AutoHashMap(u32, []u32).init(allocator);
    defer grid.deinit();

    while (true) {
        const line = (try stdin.takeDelimiter('\n')) orelse break;
        if (line.len == 0) break;
        var it = std.mem.splitSequence(u8, line, ": ");
        const device = device_to_code(it.next().?);

        var connected = std.ArrayList(u32).empty;
        var connected_it = std.mem.tokenizeScalar(u8, it.next().?, ' ');
        while (connected_it.next()) |connected_device| {
            try connected.append(allocator, device_to_code(connected_device));
        }
        try grid.put(device, try connected.toOwnedSlice(allocator));
    }

    var dfs = DFS{
        .allocator = allocator,
        .grid = &grid,
        .visited = null,
    };

    try part_one(&dfs);
    try part_two(&dfs);
}
