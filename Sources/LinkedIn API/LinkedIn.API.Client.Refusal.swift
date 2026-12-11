extension LinkedIn.API.Client {
    // UNFROZEN: LinkedIn's error answer has more fields, such as the service error code.
    public struct Refusal: Sendable, Hashable {
        public let status: Int
        public let code: String
        public let message: String

        public init(status: Int, code: String = "", message: String = "") {
            self.status = status
            self.code = code
            self.message = message
        }
    }
}
