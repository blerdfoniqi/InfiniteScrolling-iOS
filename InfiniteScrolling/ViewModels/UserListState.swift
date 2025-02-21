//
//  UserListState.swift
//  InfiniteScrolling
//

import Foundation

enum UserListState: Equatable {
    case idle
    case loading
    case refreshing(current: [User])
    case loaded(users: [User], canLoadMore: Bool, isLoadingMore: Bool)
    case empty
    case failed(message: String)
    
    var users: [User] {
        switch self {
        case .refreshing(let current),
             .loaded(let current, _, _):
            return current
        default:
            return []
        }
    }
}


