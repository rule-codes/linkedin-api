import IETF_RFC_8259
import IETF_RFC_9110

extension LinkedIn.API.Client {
    /// The Pages the signed-in member administers, with an approved role, each with its name and vanity name.
    public func organizations(access: String) async throws(Error) -> [LinkedIn.API.Organization] {
        let query = Self.form([("q", "roleAssignee"), ("role", "ADMINISTRATOR"), ("state", "APPROVED")])
        let members = try Self.members(try await rest(.get, "/organizationAcls?" + query, access: access).bytes)
        let ids = (members["elements"]?.array ?? []).compactMap { element -> String? in
            (element["organization"]?.string ?? element["organizationTarget"]?.string).map(Self.number)
        }
        var organizations: [LinkedIn.API.Organization] = []
        for id in ids { organizations.append(try await organization(id, access: access)) }
        return organizations
    }

    /// The Page `id`, with its name and vanity name.
    public func organization(_ id: String, access: String) async throws(Error) -> LinkedIn.API.Organization {
        let members = try Self.members(
            try await rest(.get, "/organizations/" + Self.escaped(id), access: access).bytes
        )
        return LinkedIn.API.Organization(
            id: members["id"]?.number?.int.map { "\($0)" } ?? id,
            name: members["localizedName"]?.string ?? "",
            vanity: members["vanityName"]?.string ?? ""
        )
    }
}
