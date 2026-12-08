extension LinkedIn.API {
    /// The characters LinkedIn's little text format reserves; each is written after a backslash to stand for
    /// itself.
    public static let reserved: Set<Character> = ["|", "{", "}", "@", "[", "]", "(", ")", "<", ">", "#", "\\", "*", "_", "~"]

    /// `text` as a post's commentary in LinkedIn's little text format: every reserved character is escaped with a
    /// backslash, except a `#` that begins a word and is followed by a letter or a digit, which stays a hashtag.
    public static func commentary(_ text: String) -> String {
        var result = ""
        var previous: Character? = nil
        let characters = Array(text)
        for (index, character) in characters.enumerated() {
            let next = index + 1 < characters.count ? characters[index + 1] : nil
            let hashtag =
                character == "#" && (previous.map(\.isWhitespace) ?? true)
                && (next?.isLetter == true || next?.isNumber == true)
            if reserved.contains(character), !hashtag { result.append("\\") }
            result.append(character)
            previous = character
        }
        return result
    }
}
