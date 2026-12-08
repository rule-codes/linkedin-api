extension LinkedIn.API {
    /// A LinkedIn Page: its numeric id, its name and its vanity name, the last part of its address on LinkedIn.
    @frozen
    public struct Organization: Sendable, Hashable {
        public let id: String
        public let name: String
        public let vanity: String

        public init(id: String, name: String = "", vanity: String = "") {
            self.id = id
            self.name = name
            self.vanity = vanity
        }
    }
}

extension LinkedIn.API.Organization {
    /// The Page's URN, as an author or an owner.
    public var urn: String { "urn:li:organization:" + id }
}
