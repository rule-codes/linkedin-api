extension LinkedIn.API {
    /// An upload of a video that LinkedIn began: the video's URN, the token that finalizes it, and the parts to
    /// send, each a byte range of the file with the address it goes to.
    @frozen
    public struct Upload: Sendable, Hashable {
        public let video: String
        public let token: String
        public let parts: [Part]

        public init(video: String, token: String, parts: [Part]) {
            self.video = video
            self.token = token
            self.parts = parts
        }
    }
}
