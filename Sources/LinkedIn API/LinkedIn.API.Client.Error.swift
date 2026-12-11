public import HTTP
public import HTTP_Client

extension LinkedIn.API.Client {
    // UNFROZEN: a list of failure kinds that gains cases.
    public enum Error: Swift.Error, Sendable, Equatable {
        case unreachable(HTTP.Client.Error)
        case refused(Refusal)
        case unreadable(String)
    }
}
