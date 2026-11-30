import StandardLibraries

/// Day 23: Category Six.
///
/// Fifty Intcode computers form a network. Each starts by reading its own address (0-49), then
/// repeatedly reads and writes packets. A packet is an `x, y` pair sent to an address. Reading
/// from an empty inbox returns -1, which tells the computer there is nothing to do. Packets sent
/// to address 255 go to the NAT, a monitor that remembers only the latest one.
///
/// Part 1 asks for the `y` of the first packet sent to 255. In part 2 the NAT wakes the network
/// when it has gone idle by forwarding its stored packet to address 0, and the answer is the
/// first `y` the NAT sends twice in a row.
///
/// The computers are ticked one instruction at a time in a fixed order, so the run is
/// deterministic.
public final class Day23 {
    public init() {}

    private static let computerCount = 50
    private static let natAddress = 255

    /// What the NAT does with the packets it receives.
    private var isPart1 = true
    private var computers = [Computer]()
    /// Values waiting to be read by each computer.
    private var inboxes = [Queue<Int>]()
    /// The values a computer has output so far for the packet it is currently writing.
    private var outgoing = [[Int]]()
    /// Whether each computer's last action was reading an empty inbox.
    private var isIdle = [Bool]()
    /// The most recent packet received by the NAT.
    private var natPacket: (x: Int, y: Int)?
    /// The answer, once found.
    private var result: Int?

    /// Runs the network. With `isPart1` set the answer is the first `y` sent to the NAT; otherwise
    /// it is the first `y` the NAT delivers to computer 0 twice in a row.
    public func part1(_ input: [Int], isPart1: Bool) -> Int {
        self.isPart1 = isPart1
        natPacket = nil
        result = nil
        inboxes = (0..<Self.computerCount).map { [$0] }
        outgoing = Array(repeating: [], count: Self.computerCount)
        isIdle = Array(repeating: false, count: Self.computerCount)
        computers = (0..<Self.computerCount).map { id in
            let computer = Computer(id: id, forceWriteMode: false)
            computer.loadProgram(input)
            computer.delegate = self
            return computer
        }

        var lastDeliveredY: Int?

        while result == nil {
            for computer in computers {
                computer.tick()
            }

            // The network is idle when nothing is in flight and every computer is waiting for input.
            if let packet = natPacket, isIdle.allSatisfy({ $0 }), inboxes.allSatisfy(\.isEmpty) {
                if packet.y == lastDeliveredY {
                    result = packet.y
                } else {
                    lastDeliveredY = packet.y
                    inboxes[0].enqueue(contentsOf: [packet.x, packet.y])
                }
            }
        }

        return result ?? -1
    }
}

extension Day23: ComputerDelegate {
    /// Supplies the next value from the computer's inbox, or -1 if it is empty.
    public func readInput(id: Int) -> Int {
        guard let value = inboxes[id].dequeue() else {
            isIdle[id] = true
            return -1
        }
        isIdle[id] = false
        return value
    }

    /// Collects output values into packets of three (address, x, y) and delivers each one.
    public func processOutput(id: Int, value: Int) {
        isIdle[id] = false
        outgoing[id].append(value)
        guard outgoing[id].count == 3 else { return }

        let packet = outgoing[id]
        outgoing[id] = []
        let (address, x, y) = (packet[0], packet[1], packet[2])

        if address == Self.natAddress {
            natPacket = (x, y)
            if isPart1 { result = y }
        } else if inboxes.indices.contains(address) {
            inboxes[address].enqueue(contentsOf: [x, y])
        }
    }

    public func computerFinished(id: Int) {}
}
