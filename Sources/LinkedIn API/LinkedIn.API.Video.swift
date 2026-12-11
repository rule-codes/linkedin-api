extension LinkedIn.API {
    // UNFROZEN: a record of LinkedIn's answer that gains fields, such as the duration.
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
