//
//  UserResponse.swift
//  InfiniteScrolling
//

import Foundation

struct UserResponse: Codable {
    let results: [User]
    let info: Info
}

struct Info: Codable {
    let page: Int
    let results: Int
}
