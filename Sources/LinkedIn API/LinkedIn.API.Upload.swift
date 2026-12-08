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

extension LinkedIn.API.Upload {
    /// One part of an upload: the address it goes to, and its first and last byte in the file, both included.
    @frozen
    public struct Part: Sendable, Hashable {
        public let address: String
        public let first: Int
        public let last: Int

        public init(address: String, first: Int, last: Int) {
            self.address = address
            self.first = first
            self.last = last
        }
    }
}
