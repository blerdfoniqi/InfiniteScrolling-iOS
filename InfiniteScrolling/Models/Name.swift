import Foundation

struct Name: Codable {
    let title: String
    let first: String
    let last: String

    var full: String {
        "\(title) \(first) \(last)"
    }
}
