import StandardLibraries

/// Day 11: Reactor.
///
/// The input lists devices and the devices their output is connected to, forming a directed graph
/// with no loops. Part 1 counts the distinct paths from `you` to `out`. Part 2 counts the paths
/// from `svr` to `out` that pass through both `dac` and `fft`.
///
/// There are far too many paths to walk one by one, but the number of paths from a device onwards
/// depends only on the device (and, for part 2, which required devices were already visited).
/// Counting paths with memoisation therefore touches each device only a handful of times.
public struct Day11 {
    public init() {}

    /// Part 1: how many different paths lead from `you` to `out`.
    public func part1(_ input: [String]) -> Int {
        var counter = PathCounter(devices: parse(input), required: [])
        return counter.paths(from: "you")
    }

    /// Part 2: how many paths lead from `svr` to `out` while visiting both `dac` and `fft`.
    public func part2(_ input: [String]) -> Int {
        var counter = PathCounter(devices: parse(input), required: ["dac", "fft"])
        return counter.paths(from: "svr")
    }

    private static let destination = "out"

    /// Counts paths to `out` that visit every required device.
    private struct PathCounter {
        /// A device together with the required devices seen on the way to it, as a bit mask.
        struct State: Hashable {
            let device: String
            let visited: Int
        }

        let devices: [String: [String]]
        let required: [String]
        var cache: [State: Int] = [:]

        init(devices: [String: [String]], required: [String]) {
            self.devices = devices
            self.required = required
        }

        func mask(for device: String) -> Int {
            required.firstIndex(of: device).map { 1 << $0 } ?? 0
        }

        /// The number of paths from `start` to `out` that pass through every required device.
        mutating func paths(from start: String) -> Int {
            count(State(device: start, visited: mask(for: start)))
        }

        /// The memoised count of paths onwards from a device in a given state.
        ///
        /// Reaching `out` is one path if all required devices were seen, otherwise none. For any
        /// other device the paths are the sum over each device it outputs to. Unknown devices
        /// with no outputs are dead ends.
        private mutating func count(_ state: State) -> Int {
            if state.device == Day11.destination {
                return state.visited == (1 << required.count) - 1 ? 1 : 0
            }
            if let cached = cache[state] { return cached }

            var total = 0
            for next in devices[state.device] ?? [] {
                total += count(State(device: next, visited: state.visited | mask(for: next)))
            }

            cache[state] = total
            return total
        }
    }

    /// Reads lines such as `aaa: you hhh` into a lookup from device to its outputs.
    private func parse(_ input: [String]) -> [String: [String]] {
        var devices: [String: [String]] = [:]

        for line in input {
            let parts = line.split(whereSeparator: { $0 == ":" || $0 == " " }).map(String.init)
            guard let name = parts.first else { continue }
            devices[name] = Array(parts.dropFirst())
        }

        return devices
    }
}
