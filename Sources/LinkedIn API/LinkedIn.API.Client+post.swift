public import Byte
import IETF_RFC_8259
import IETF_RFC_9110

extension LinkedIn.API.Client {
    /// Begins an upload of a video of `size` bytes owned by the Page `owner` (its URN). Gives the video's URN and
    /// the parts to send; nothing is sent yet.
    public func initialize(owner: String, size: Int, access: String) async throws(Error) -> LinkedIn.API.Upload {
        let request: IETF.RFC.`8259`.Object = [
            "initializeUploadRequest": .object([
                "owner": .string(owner), "fileSizeBytes": .number(.init(size)),
                "uploadCaptions": .bool(false), "uploadThumbnail": .bool(false),
            ])
        ]
        let members = try Self.members(
            try await rest(.post, "/videos?action=initializeUpload", .object(request), access: access).bytes
        )
        let value = members["value"]?.object ?? members
        guard let video = value["video"]?.string else { throw .unreadable("video") }
        let parts = (value["uploadInstructions"]?.array ?? []).compactMap { part -> LinkedIn.API.Upload.Part? in
            guard let address = part["uploadUrl"]?.string, let first = part["firstByte"]?.number?.int,
                let last = part["lastByte"]?.number?.int
            else { return nil }
            return LinkedIn.API.Upload.Part(address: address, first: first, last: last)
        }
        guard !parts.isEmpty else { throw .unreadable("uploadInstructions") }
        return LinkedIn.API.Upload(video: video, token: value["uploadToken"]?.string ?? "", parts: parts)
    }

    /// Sends `bytes`, one part of an upload, to its address, and gives the part's id (the ETag LinkedIn answers
    /// with). The address carries its own authority, so no token is sent.
    public func send(_ bytes: [Byte], to part: LinkedIn.API.Upload.Part) async throws(Error) -> String {
        let answer = try accepted(
            try await answer(.put, part.address, headers: [("Content-Type", "application/octet-stream")], content: bytes)
        )
        guard let tag = answer.header("etag") else { throw .unreadable("etag") }
        return tag
    }

    /// Ends the upload once all its parts are sent, with the ids of the parts in the order of the upload.
    public func finalize(_ upload: LinkedIn.API.Upload, parts: [String], access: String) async throws(Error) {
        let request: IETF.RFC.`8259`.Object = [
            "finalizeUploadRequest": .object([
                "video": .string(upload.video), "uploadToken": .string(upload.token),
                "uploadedPartIds": .array(.init(parts.map { .string($0) })),
            ])
        ]
        _ = try await rest(.post, "/videos?action=finalizeUpload", .object(request), access: access)
    }

    /// The video `id` (its URN) with its status.
    public func video(_ id: String, access: String) async throws(Error) -> LinkedIn.API.Video {
        let members = try Self.members(try await rest(.get, "/videos/" + Self.escaped(id), access: access).bytes)
        guard let status = members["status"]?.string else { throw .unreadable("status") }
        return LinkedIn.API.Video(id: id, status: status, reason: members["processingFailureReason"]?.string)
    }

    /// Posts `text` as the Page `author` (its URN), publicly, with the video `video` (its URN) when there is one,
    /// and gives the post's URN. The text is written in the little text format here
    /// (``LinkedIn/API/commentary(_:)``).
    public func post(_ text: String, author: String, video: String? = nil, access: String) async throws(Error) -> String {
        var body: IETF.RFC.`8259`.Object = [
            "author": .string(author), "commentary": .string(LinkedIn.API.commentary(text)),
            "visibility": .string("PUBLIC"),
            "distribution": .object([
                "feedDistribution": .string("MAIN_FEED"), "targetEntities": .array([]),
                "thirdPartyDistributionChannels": .array([]),
            ]),
            "lifecycleState": .string("PUBLISHED"), "isReshareDisabledByAuthor": .bool(false),
        ]
        if let video { body["content"] = .object(["media": .object(["id": .string(video)])]) }
        let answer = try await rest(.post, "/posts", .object(body), access: access)
        guard let id = answer.header("x-restli-id") else { throw .unreadable("x-restli-id") }
        return id
    }

    /// The Page `author`'s (its URN) own latest posts, newest first, at most `count` (up to 100).
    public func posts(of author: String, count: Int = 20, access: String) async throws(Error) -> [LinkedIn.API.Post] {
        let query = Self.form([("author", author), ("q", "author"), ("count", "\(count)"), ("sortBy", "CREATED")])
        let members = try Self.members(
            try await rest(.get, "/posts?" + query, headers: [("X-RestLi-Method", "FINDER")], access: access).bytes
        )
        return (members["elements"]?.array ?? []).compactMap { value in
            guard let id = value["id"]?.string else { return nil }
            return LinkedIn.API.Post(
                id: id,
                media: value["content"]?["media"]?["id"]?.string,
                created: value["createdAt"]?.number?.int
            )
        }
    }
}
