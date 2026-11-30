/// Errors thrown while parsing or solving the 2018 puzzles.
public enum Errors: Error {
    case invalidFabricCode
    case noUniqueClaimFound
    case dateContersionFailed
    case invalidReposeLineDataType
}
