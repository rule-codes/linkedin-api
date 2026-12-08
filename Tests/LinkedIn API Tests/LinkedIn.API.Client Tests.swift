import Byte
import HTTP
import HTTP_Client
import IETF_RFC_9110
import LinkedIn_API
import Synchronization
import Testing

@Suite
struct `LinkedIn.API.Client Tests` {
    struct Seen: Equatable {
        var method: String
        var address: String
        var authorization: String?
        var version: String?
        var body: String
    }

    typealias Reply = (part: String, status: Int, headers: [(String, String)], body: String)

    /// LinkedIn as a list of answers: each request is recorded and gets the first answer left whose part its
    /// address holds.
    final class Wire: Sendable {
        let seen = Mutex<[Seen]>([])
        let answers: Mutex<[Reply]>

        init(_ answers: [Reply]) {
            self.answers = Mutex(answers)
        }

        var client: LinkedIn.API.Client {
            let http = HTTP.Client { [self] request throws(HTTP.Client.Error) in
                let address = request.target.reference ?? ""
                func header(_ name: String) -> String? {
                    request.headers.first { $0.name.description.lowercased() == name }?.value.description
                }
                let body = String(decoding: (request.content ?? []).map(\.bitPattern), as: UTF8.self)
                seen.withLock {
                    $0.append(
                        Seen(
                            method: "\(request.method)",
                            address: address,
                            authorization: header("authorization"),
                            version: header("linkedin-version"),
                            body: body
                        )
                    )
                }
                let answer = answers.withLock { answers -> Reply? in
                    guard let index = answers.firstIndex(where: { address.contains($0.part) }) else {
                        return nil
                    }
                    return answers.remove(at: index)
                }
                guard let answer else { throw .unreachable }
                return IETF.RFC.`9110`.Message.Response(
                    status: .init(answer.status),
                    headers: .init(
                        answer.headers.map {
                            IETF.RFC.`9110`.Field(name: .init(unchecked: $0.0), value: .init(unchecked: $0.1))
                        }
                    ),
                    content: answer.body.utf8.map { Byte($0) }
                )
            }
            return LinkedIn.API.Client(client: http, credential: .init(id: "app", secret: "invented"))
        }

        var all: [Seen] { seen.withLock { $0 } }
    }

    @Test func `consent names the app, the redirect, the state and the scopes joined by spaces`() {
        let address = Wire([]).client.consent(
            state: "s",
            redirect: "https://site.example/back",
            scopes: ["w_organization_social", "r_organization_social"]
        )
        #expect(
            address
                == "https://www.linkedin.com/oauth/v2/authorization?response_type=code&client_id=app&redirect_uri=https%3A%2F%2Fsite.example%2Fback&state=s&scope=w_organization_social%20r_organization_social"
        )
    }

    @Test func `a code and a refresh token are exchanged with the app's id and secret in the form`() async throws {
        let wire = Wire([
            (
                "accessToken", 200, [],
                #"{"access_token":"a1","expires_in":5184000,"refresh_token":"r1","refresh_token_expires_in":31536000}"#
            ),
            ("accessToken", 200, [], #"{"access_token":"a2","expires_in":5184000}"#),
        ])
        #expect(
            try await wire.client.token(code: "c", redirect: "https://site.example/back")
                == .init(access: "a1", lifetime: 5_184_000, refresh: "r1", refreshLifetime: 31_536_000)
        )
        #expect(try await wire.client.token(refreshing: "r1") == .init(access: "a2", lifetime: 5_184_000))
        #expect(
            wire.all.map(\.body) == [
                "grant_type=authorization_code&code=c&redirect_uri=https%3A%2F%2Fsite.example%2Fback&client_id=app&client_secret=invented",
                "grant_type=refresh_token&refresh_token=r1&client_id=app&client_secret=invented",
            ]
        )
        #expect(wire.all.allSatisfy { $0.authorization == nil })
    }

    @Test func `the Pages a member administers are read with their names`() async throws {
        let wire = Wire([
            (
                "organizationAcls", 200, [],
                #"{"elements":[{"organization":"urn:li:organization:12","role":"ADMINISTRATOR","state":"APPROVED"},{"organizationTarget":"urn:li:organization:13"}]}"#
            ),
            ("organizations/12", 200, [], #"{"id":12,"localizedName":"Lantern","vanityName":"lantern"}"#),
            ("organizations/13", 200, [], #"{"id":13,"localizedName":"Other","vanityName":"other"}"#),
        ])
        #expect(
            try await wire.client.organizations(access: "t") == [
                .init(id: "12", name: "Lantern", vanity: "lantern"), .init(id: "13", name: "Other", vanity: "other"),
            ]
        )
        #expect(wire.all[0].address.hasSuffix("/rest/organizationAcls?q=roleAssignee&role=ADMINISTRATOR&state=APPROVED"))
        #expect(wire.all.allSatisfy { $0.authorization == "Bearer t" && $0.version == LinkedIn.API.Client.version })
    }

    @Test func `a video is uploaded in the parts LinkedIn gives, without a token, and finalized with their ids`() async throws {
        let wire = Wire([
            (
                "initializeUpload", 200, [],
                #"{"value":{"video":"urn:li:video:V","uploadToken":"u","uploadInstructions":[{"uploadUrl":"https://up.example/1","firstByte":0,"lastByte":1},{"uploadUrl":"https://up.example/2","firstByte":2,"lastByte":2}]}}"#
            ),
            ("up.example/1", 200, [("ETag", "e1")], ""),
            ("finalizeUpload", 200, [], ""),
            ("videos/urn%3Ali%3Avideo%3AV", 200, [], #"{"status":"PROCESSING_FAILED","processingFailureReason":"codec"}"#),
        ])
        let client = wire.client
        let upload = try await client.initialize(owner: "urn:li:organization:12", size: 3, access: "t")
        #expect(
            upload.parts == [.init(address: "https://up.example/1", first: 0, last: 1), .init(address: "https://up.example/2", first: 2, last: 2)]
        )
        #expect(try await client.send([1, 2].map { Byte($0 as UInt8) }, to: upload.parts[0]) == "e1")
        try await client.finalize(upload, parts: ["e1", "e2"], access: "t")
        #expect(try await client.video(upload.video, access: "t") == .init(id: "urn:li:video:V", status: "PROCESSING_FAILED", reason: "codec"))
        #expect(wire.all[0].body.contains(#""owner":"urn:li:organization:12""#) && wire.all[0].body.contains(#""fileSizeBytes":3"#))
        #expect(wire.all[1].method == "PUT" && wire.all[1].authorization == nil && wire.all[1].body == "\u{1}\u{2}")
        #expect(wire.all[2].body.contains(#""uploadedPartIds":["e1","e2"]"#) && wire.all[2].body.contains(#""uploadToken":"u""#))
    }

    @Test func `a post goes out as the Page with the video, and its URN comes from the answer's header`() async throws {
        let wire = Wire([("/rest/posts", 201, [("x-restli-id", "urn:li:share:9")], "")])
        let id = try await wire.client.post("A (lantern) #law", author: "urn:li:organization:12", video: "urn:li:video:V", access: "t")
        #expect(id == "urn:li:share:9")
        #expect(LinkedIn.API.Post(id: id).address == "https://www.linkedin.com/feed/update/urn:li:share:9/")
        let body = wire.all[0].body
        #expect(body.contains(#""commentary":"A \\(lantern\\) #law""#))
        #expect(body.contains(#""content":{"media":{"id":"urn:li:video:V"}}"#) && body.contains(#""author":"urn:li:organization:12""#))
    }

    @Test func `the Page's own posts are listed with their media`() async throws {
        let wire = Wire([
            (
                "/rest/posts?", 200, [],
                #"{"elements":[{"id":"urn:li:share:9","createdAt":1796839200000,"content":{"media":{"id":"urn:li:video:V"}}},{"id":"urn:li:share:8","content":{}}]}"#
            )
        ])
        #expect(
            try await wire.client.posts(of: "urn:li:organization:12", access: "t") == [
                .init(id: "urn:li:share:9", media: "urn:li:video:V", created: 1_796_839_200_000), .init(id: "urn:li:share:8"),
            ]
        )
        #expect(wire.all[0].address.hasSuffix("/rest/posts?author=urn%3Ali%3Aorganization%3A12&q=author&count=20&sortBy=CREATED"))
    }

    @Test func `an answer outside 2xx is refused with LinkedIn's code and message`() async throws {
        let wire = Wire([
            ("organizations/12", 401, [], #"{"status":401,"serviceErrorCode":65601,"code":"REVOKED_ACCESS_TOKEN","message":"The token used in the request has been revoked by the user"}"#),
            ("accessToken", 400, [], #"{"error":"invalid_request","error_description":"The provided refresh token is invalid"}"#),
        ])
        await #expect(throws: LinkedIn.API.Client.Error.refused(.init(status: 401, code: "REVOKED_ACCESS_TOKEN", message: "The token used in the request has been revoked by the user"))) {
            try await wire.client.organization("12", access: "t")
        }
        await #expect(throws: LinkedIn.API.Client.Error.refused(.init(status: 400, code: "invalid_request", message: "The provided refresh token is invalid"))) {
            try await wire.client.token(refreshing: "r")
        }
    }

    @Test func `commentary escapes every reserved character and keeps a hashtag`() {
        #expect(LinkedIn.API.commentary("#law a_b (c) @d #1 x#y # e \\") == ##"#law a\_b \(c\) \@d #1 x\#y \# e \\"##)
        #expect(LinkedIn.API.commentary("https://rule.law/a_b?c=(d)") == #"https://rule.law/a\_b?c=\(d\)"#)
    }
}
