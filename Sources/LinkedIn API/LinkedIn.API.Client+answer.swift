import Byte
import HTTP
import HTTP_Client
import IETF_RFC_3986
import IETF_RFC_8259
import IETF_RFC_9110

extension LinkedIn.API.Client {
    struct Answer {
        let status: Int
        let headers: [(name: String, value: String)]
        let bytes: [UInt8]

        /// The value of the header `name`, written in lower case.
        func header(_ name: String) -> String? {
            headers.first { $0.name == name }?.value
        }
    }

    func answer(
        _ method: IETF.RFC.`9110`.Method,
        _ address: String,
        authorization: String? = nil,
        headers extra: [(String, String)] = [],
        content: [Byte]? = nil
    ) async throws(Error) -> Answer {
        var fields = extra
        if let authorization { fields.append(("Authorization", authorization)) }
        let request = IETF.RFC.`9110`.Message.Request(
            method: method,
            target: .resource(IETF.RFC.`3986`.URI(unchecked: address)),
            headers: .init(
                fields.map {
                    IETF.RFC.`9110`.Field(name: .init(unchecked: $0.0), value: .init(unchecked: $0.1))
                }
            ),
            content: content
        )
        let response: IETF.RFC.`9110`.Message.Response<[Byte]>
        do throws(HTTP.Client.Error) {
            response = try await client.send(request)
        } catch {
            throw .unreachable(error)
        }
        return Answer(
            status: Int(response.status.code),
            headers: response.headers.map {
                (name: $0.name.description.lowercased(), value: $0.value.description)
            },
            bytes: (response.content ?? []).map(\.bitPattern)
        )
    }

    /// A call to the REST API: the token in the Authorization header, so it never stands in an address, with the
    /// API's version and protocol, and `value` as JSON when there is one.
    func rest(
        _ method: IETF.RFC.`9110`.Method,
        _ path: String,
        _ value: IETF.RFC.`8259`.Value? = nil,
        headers extra: [(String, String)] = [],
        access: String
    ) async throws(Error) -> Answer {
        try accepted(
            try await answer(
                method,
                Self.api + path,
                authorization: "Bearer " + access,
                headers: [
                    ("Accept", "application/json"), ("LinkedIn-Version", version),
                    ("X-Restli-Protocol-Version", "2.0.0"),
                ] + (value == nil ? [] : [("Content-Type", "application/json")]) + extra,
                content: value.map { IETF.RFC.`8259`.Encode.encode($0).map { Byte($0) } }
            )
        )
    }

    func accepted(_ answer: Answer) throws(Error) -> Answer {
        guard (200..<300).contains(answer.status) else { throw .refused(Self.refusal(answer)) }
        return answer
    }

    static func members(_ bytes: [UInt8], _ name: String = "") throws(Error) -> IETF.RFC.`8259`.Object {
        guard let value = try? IETF.RFC.`8259`.Decode.parse(bytes.map(Byte.init(bitPattern:))),
            let object = value.object
        else {
            throw .unreadable(name)
        }
        return object
    }

    /// What LinkedIn said in an answer outside 2xx: its `code` (or `serviceErrorCode`) and `message`, or an OAuth
    /// `error` and `error_description`.
    static func refusal(_ answer: Answer) -> Refusal {
        guard let object = try? members(answer.bytes) else { return Refusal(status: answer.status) }
        if let error = object["error"]?.string {
            return Refusal(
                status: answer.status,
                code: error,
                message: object["error_description"]?.string ?? ""
            )
        }
        return Refusal(
            status: answer.status,
            code: object["code"]?.string ?? object["serviceErrorCode"]?.number?.int.map { "\($0)" } ?? "",
            message: object["message"]?.string ?? ""
        )
    }

    static func escaped(_ text: String) -> String {
        let digits = Array("0123456789ABCDEF".utf8)
        var result: [UInt8] = []
        for byte in text.utf8 {
            switch byte {
            case UInt8(ascii: "a")...UInt8(ascii: "z"), UInt8(ascii: "A")...UInt8(ascii: "Z"),
                UInt8(ascii: "0")...UInt8(ascii: "9"),
                UInt8(ascii: "-"), UInt8(ascii: "."), UInt8(ascii: "_"), UInt8(ascii: "~"):
                result.append(byte)
            default:
                result.append(UInt8(ascii: "%"))
                result.append(digits[Int(byte >> 4)])
                result.append(digits[Int(byte & 15)])
            }
        }
        return String(decoding: result, as: UTF8.self)
    }

    static func form(_ fields: [(String, String)]) -> String {
        fields.map { escaped($0.0) + "=" + escaped($0.1) }.joined(separator: "&")
    }

    /// The number at the end of `urn` (`urn:li:organization:123` gives `123`).
    static func number(_ urn: String) -> String {
        urn.split(separator: ":").last.map(String.init) ?? urn
    }
}
