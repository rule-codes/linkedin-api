import Byte
public import HTTP
public import HTTP_Client
import IETF_RFC_8259
import IETF_RFC_9110

extension LinkedIn.API {
    /// LinkedIn's REST API for one LinkedIn app, over an HTTP client, at one version of the API. It keeps nothing
    /// between calls.
    @frozen
    public struct Client: Sendable {
        public let client: HTTP.Client
        public let credential: Credential
        public let version: String

        public init(client: HTTP.Client, credential: Credential, version: String = Self.version) {
            self.client = client
            self.credential = credential
            self.version = version
        }
    }
}

extension LinkedIn.API.Client {
    public static let consent = "https://www.linkedin.com/oauth/v2/authorization"
    public static let tokens = "https://www.linkedin.com/oauth/v2/accessToken"
    public static let api = "https://api.linkedin.com/rest"
    /// The version of the API each call names, as `YYYYMM`; LinkedIn supports a version for at least a year.
    public static let version = "202611"
}

extension LinkedIn.API.Client {
    /// The address where a member signs in with LinkedIn and grants `scopes`; LinkedIn sends them on to `redirect`
    /// with `state` and a code.
    public func consent(state: String, redirect: String, scopes: [String]) -> String {
        Self.consent + "?"
            + Self.form([
                ("response_type", "code"), ("client_id", credential.id), ("redirect_uri", redirect),
                ("state", state), ("scope", scopes.joined(separator: " ")),
            ])
    }

    /// The tokens for `code`, which LinkedIn handed to `redirect`.
    public func token(code: String, redirect: String) async throws(Error) -> Token {
        try await token([("grant_type", "authorization_code"), ("code", code), ("redirect_uri", redirect)])
    }

    /// A new access token for the `refresh` token.
    public func token(refreshing refresh: String) async throws(Error) -> Token {
        try await token([("grant_type", "refresh_token"), ("refresh_token", refresh)])
    }

    /// The token endpoint, with the app's id and secret in the form.
    func token(_ fields: [(String, String)]) async throws(Error) -> Token {
        let answer = try accepted(
            try await answer(
                .post,
                Self.tokens,
                headers: [("Content-Type", "application/x-www-form-urlencoded")],
                content: Self.form(fields + [("client_id", credential.id), ("client_secret", credential.secret)])
                    .utf8.map { Byte($0) }
            )
        )
        let members = try Self.members(answer.bytes)
        guard let access = members["access_token"]?.string else { throw .unreadable("access_token") }
        return Token(
            access: access,
            lifetime: members["expires_in"]?.number?.int,
            refresh: members["refresh_token"]?.string,
            refreshLifetime: members["refresh_token_expires_in"]?.number?.int
        )
    }
}
