extension LinkedIn.API {
    // UNFROZEN: LinkedIn's upload answer gains fields, such as the caption and thumbnail addresses.
    public struct Upload: Sendable, Hashable {
        public let video: String
        public let token: String
        public let parts: [Part]

        public init(video: String, token: String, parts: [Part]) {
            self.video = video
            self.token = token
            self.parts = parts
        }
    }
}
