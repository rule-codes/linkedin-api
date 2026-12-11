extension LinkedIn.API {
    // UNFROZEN: a record of a LinkedIn Page that gains fields, such as the logo.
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
    public var urn: String { "urn:li:organization:" + id }
}
