extension LinkedIn.API.Client {
    // UNFROZEN: the token answer gains fields, such as the granted scope.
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
