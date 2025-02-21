import Foundation

struct User: Codable, Identifiable, Equatable {
    let gender: String
    let name: Name
    let location: Location
    let email: String
    let login: Login
    let picture: Picture
    let nat: String

    // Converts the 2-letter "nat" code (e.g. "CH") into a flag emoji (e.g. 🇨🇭)
    // 127397 is he Unicode scalar offset for regional indicator symbols
    var flag: String {
        nat.uppercased()
            .unicodeScalars
            .compactMap { UnicodeScalar(127397 + $0.value) }
            .map(String.init)
            .joined()
    }

    var id: String { login.uuid }

    static func == (lhs: User, rhs: User) -> Bool {
        lhs.id == rhs.id
    }
}
