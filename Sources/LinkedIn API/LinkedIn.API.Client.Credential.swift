extension LinkedIn.API.Client {
    /// A LinkedIn app's OAuth 2.0 client id and secret.
    @frozen
    public struct Credential: Sendable, Hashable {
        public let id: String
        public let secret: String

        public init(id: String, secret: String) {
            self.id = id
            self.secret = secret
        }
    }
}
