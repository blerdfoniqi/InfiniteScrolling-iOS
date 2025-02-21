//
//  PaginationConfig.swift
//  InfiniteScrolling
//

import Foundation

struct PaginationConfig: Equatable {
    let initialPage: Int
    let pageSize: Int
    let prefetchThreshold: Int
    
    static let `default` = PaginationConfig(
        initialPage: 1,
        pageSize: 20,
        prefetchThreshold: 5
    )
}


