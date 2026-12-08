extension LinkedIn.API {
    /// A video as LinkedIn reports it: its URN, its status as LinkedIn's own word (`WAITING_UPLOAD`, `PROCESSING`,
    /// `AVAILABLE`, `PROCESSING_FAILED`), and the reason when its processing failed.
    @frozen
    public struct Video: Sendable, Hashable {
        public let id: String
        public let status: String
        public let reason: String?

        public init(id: String, status: String, reason: String? = nil) {
            self.id = id
            self.status = status
            self.reason = reason
        }
    }
}
