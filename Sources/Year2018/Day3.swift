import StandardLibraries

/// Day 3: No Matter How You Slice It.
///
/// Elves claim rectangles of fabric (`#id @ x,y: WxH`). Part 1 counts the square inches claimed
/// by two or more elves; part 2 finds the one claim that overlaps nobody. Both are solved by
/// recording, for every square inch, which claims cover it.

/// One rectangular fabric claim.
struct FabricClaim {
    let id: Int
    let x: Int
    let y: Int
    let width: Int
    let height: Int

    /// Every square inch covered by this claim.
    var squares: [Point] {
        (x ..< x + width).flatMap { column in
            (y ..< y + height).map { Point(column, $0) }
        }
    }
}

private let claimRegex = try! RegularExpression(pattern: #"^#(\d+) @ (\d+),(\d+): (\d+)x(\d+)$"#)

/// Parses a line such as `#123 @ 3,2: 5x4`.
func parseFabricClaim(_ input: String) throws -> FabricClaim {
    guard let match = try? claimRegex.match(input),
          let id = try? match.integer(at: 0),
          let x = try? match.integer(at: 1),
          let y = try? match.integer(at: 2),
          let width = try? match.integer(at: 3),
          let height = try? match.integer(at: 4)
    else { throw Errors.invalidFabricCode }

    return FabricClaim(id: id, x: x, y: y, width: width, height: height)
}

/// Parses every claim, keyed by claim ID.
func parseFabricClaims(_ input: [String]) throws -> [Int: FabricClaim] {
    try input.reduce(into: [:]) { claims, line in
        let claim = try parseFabricClaim(line)
        claims[claim.id] = claim
    }
}

/// Maps each square inch to the IDs of the claims covering it.
func mapClaimData(_ claims: [Int: FabricClaim]) -> [Point: [Int]] {
    var map = [Point: [Int]]()
    for claim in claims.values {
        for square in claim.squares {
            map[square, default: []].append(claim.id)
        }
    }
    return map
}

/// Part 1: the number of square inches covered by more than one claim.
public func mapClaims(_ input: [String]) throws -> Int {
    let map = mapClaimData(try parseFabricClaims(input))
    return map.values.count { $0.count > 1 }
}

/// Part 2: the ID of the only claim that overlaps no other.
///
/// A claim is overlap-free exactly when every one of its squares is covered by it alone, so we
/// count the exclusively owned squares per claim and look for the claim whose count equals its
/// area. At most one claim can satisfy this, so dictionary order cannot affect the result.
public func findUniqueClaim(_ input: [String]) throws -> Int {
    let claims = try parseFabricClaims(input)
    var exclusiveSquares = [Int: Int]()
    for ids in mapClaimData(claims).values where ids.count == 1 {
        exclusiveSquares[ids[0], default: 0] += 1
    }

    for (id, count) in exclusiveSquares {
        if let claim = claims[id], claim.width * claim.height == count { return id }
    }

    throw Errors.noUniqueClaimFound
}
