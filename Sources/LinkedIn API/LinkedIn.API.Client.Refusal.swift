extension LinkedIn.API.Client {
    /// An answer outside 2xx: its status, and LinkedIn's code and message when it gave them. An OAuth error gives
    /// its `error` as the code and its `error_description` as the message.
    @frozen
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
