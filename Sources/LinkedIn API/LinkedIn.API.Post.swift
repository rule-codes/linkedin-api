extension LinkedIn.API {
    /// A post on LinkedIn: its URN (`urn:li:share:…` or `urn:li:ugcPost:…`), the URN of its media when it has
    /// any, and when it was made, in milliseconds since 1970.
    @frozen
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
    /// The address of the post on LinkedIn.
    public var address: String { "https://www.linkedin.com/feed/update/" + id + "/" }
}
