extension LinkedIn.API.Client {
    /// An access token with the seconds it lasts, and the refresh token with the seconds it lasts when LinkedIn gave
    /// one: it gives them only to apps it approved for refresh. A refresh gives a new access token; the refresh
    /// token's lifetime counts on from the consent and is never extended.
    @frozen
    public struct Token: Sendable, Hashable {
        public let access: String
        public let lifetime: Int?
        public let refresh: String?
        public let refreshLifetime: Int?

        public init(access: String, lifetime: Int? = nil, refresh: String? = nil, refreshLifetime: Int? = nil) {
            self.access = access
            self.lifetime = lifetime
            self.refresh = refresh
            self.refreshLifetime = refreshLifetime
        }
    }
}
