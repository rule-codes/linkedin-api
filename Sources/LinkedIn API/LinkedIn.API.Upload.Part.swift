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
