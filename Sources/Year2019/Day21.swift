import StandardLibraries

/// Day 21: Springdroid Adventure.
///
/// A springdroid walks along a corridor with holes in it. It can only jump (landing four tiles
/// ahead) and is programmed with "springscript": boolean instructions (`AND`, `OR`, `NOT`) on
/// sensor registers `A`-`D` (is there ground 1-4 tiles ahead; `E`-`I` extend to nine in run mode)
/// and the writable registers `T` and `J`. If `J` is true at the end of the script, the droid
/// jumps. The program ends with `WALK` or `RUN` to start the droid.
///
/// The scripts are worked out by hand and passed in by the caller. This class feeds the script to
/// the droid as ASCII text, and reports the amount of hull damage the droid prints as the final,
/// non-ASCII number if it makes it across.
public struct Day21 {
    public init() {}

    /// Runs the springdroid with `springScriptProgram` and returns the hull damage reported.
    ///
    /// Everything the droid prints is ASCII (its prompts and a picture of where it fell) except
    /// for the final damage number. That number is larger than any ASCII value, so the last
    /// output above 127 is the answer. If the droid falls into a hole, only a picture is printed
    /// and `0` is returned.
    public func part1(_ input: [Int], springScriptProgram: String) -> Int {
        let text = springScriptProgram.hasSuffix("\n") ? springScriptProgram : springScriptProgram + "\n"
        let script = text.toAscii()
        let outputs = IntcodeRunner(program: input).run(inputs: script)
        return outputs.last { $0 > 127 } ?? 0
    }
}
