extension LinkedIn.API {
    // UNFROZEN: a record of LinkedIn's answer that gains fields, such as the commentary.
    public struct Post: Sendable, Hashable {
        public let id: String
        public let media: String?
        public let created: Int?

        public init(id: String, media: String? = nil, created: Int? = nil) {
            self.id = id
            self.media = media
            self.created = created
        }
    }
}

extension LinkedIn.API.Post {
    public var address: String { "https://www.linkedin.com/feed/update/" + id + "/" }
}
