import StandardLibraries

/// Day 11: Dumbo Octopus.
///
/// A 10x10 grid of octopuses each has an energy level from 0 to 9. In each step every level goes up
/// by one, and any octopus above 9 flashes, which raises all eight neighbours by one and so can
/// trigger further flashes. An octopus flashes at most once per step, then resets to 0. Part 1
/// counts the flashes over a number of steps, and part 2 finds the first step on which every
/// octopus flashes.
public struct Day11 {
    public init() {}

    /// Part 1: the total number of flashes after `steps` steps.
    public func part1(_ input: [String], steps: Int = 100) -> Int {
        var grid = Grid<Int>(input)
        return (0..<steps).reduce(0) { total, _ in total + step(&grid) }
    }

    /// Part 2: the first step during which all the octopuses flash at the same time.
    public func part2(_ input: [String]) -> Int {
        var grid = Grid<Int>(input)
        var stepNumber = 1
        while step(&grid) < grid.items.count {
            stepNumber += 1
        }
        return stepNumber
    }

    /// Advances the grid by one step and returns how many octopuses flashed.
    ///
    /// The whole grid is increased first, and every octopus now above 9 goes onto a stack of
    /// octopuses waiting to flash. Taking each from the stack raises its neighbours, and any
    /// neighbour that newly passes 9 joins the stack. Checking against `flashed` stops an octopus
    /// flashing twice, since its level keeps rising until the end of the step. Finally every
    /// octopus that flashed is reset to 0.
    private func step(_ grid: inout Grid<Int>) -> Int {
        var pending = [Point]()
        var flashed = Set<Point>()

        for index in grid.items.indices {
            grid.items[index] += 1
            if grid.items[index] > 9 {
                let point = grid.point(for: index)
                pending.append(point)
                flashed.insert(point)
            }
        }

        while let point = pending.popLast() {
            for neighbour in point.neighbors(false, max: grid.bottomRight) {
                grid[neighbour] += 1
                if grid[neighbour] > 9 && flashed.insert(neighbour).inserted {
                    pending.append(neighbour)
                }
            }
        }

        for point in flashed {
            grid[point] = 0
        }
        return flashed.count
    }
}
