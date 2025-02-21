//
//  UserViewModel.swift
//  InfiniteScrolling
//

import Foundation
import Combine

@MainActor
final class UserViewModel: ObservableObject {
    @Published private(set) var state: UserListState = .idle
    
    private var currentPage: Int
    private var canLoadMore = true
    private let config: PaginationConfig
    private let userService: UserServiceProtocol
    private var fetchTask: Task<Void, Never>?
    private var cachedUsers: [User] = []
    
    private enum FetchTrigger {
        case initial
        case refresh
        case pagination
    }
    
    convenience init(userService: UserServiceProtocol) {
        self.init(userService: userService, paginationConfig: .default)
    }
    
    init(
        userService: UserServiceProtocol,
        paginationConfig: PaginationConfig
    ) {
        self.userService = userService
        self.config = paginationConfig
        self.currentPage = paginationConfig.initialPage
    }
    
    deinit {
        fetchTask?.cancel()
    }
    
    func loadInitialIfNeeded() {
        guard case .idle = state else { return }
        startFetchTask(trigger: .initial)
    }
    
    func refresh() async {
        let task = startFetchTask(trigger: .refresh)
        await task?.value
    }
    
    @discardableResult
    func retry() -> Task<Void, Never>? {
        startFetchTask(trigger: .initial)
    }
    
    @discardableResult
    func loadMoreContentIfNeeded(currentItem item: User) -> Task<Void, Never>? {
        guard canLoadMore else { return nil }
        guard cachedUsers.count >= config.prefetchThreshold else { return nil }
        guard let itemIndex = cachedUsers.firstIndex(where: { $0.id == item.id }) else { return nil }

        let thresholdIndex = max(cachedUsers.count - config.prefetchThreshold, 0)
        guard itemIndex >= thresholdIndex else { return nil }
        
        return startFetchTask(trigger: .pagination)
    }
    
    @discardableResult
    private func startFetchTask(trigger: FetchTrigger) -> Task<Void, Never>? {
        if trigger != .pagination {
            fetchTask?.cancel()
        } else if fetchTask != nil {
            // A paginated request is already in flight
            return nil
        }
        
        let task = Task { [weak self] in
            guard let self else { return }
            await self.performFetch(trigger: trigger)
        }
        
        fetchTask = task
        return task
    }
    
    private func performFetch(trigger: FetchTrigger) async {
        defer { fetchTask = nil }
        
        switch trigger {
        case .initial:
            currentPage = config.initialPage
            canLoadMore = true
            cachedUsers.removeAll()
            state = .loading
        case .refresh:
            currentPage = config.initialPage
            canLoadMore = true
            state = .refreshing(current: cachedUsers)
        case .pagination:
            guard canLoadMore else { return }
            state = .loaded(
                users: cachedUsers,
                canLoadMore: canLoadMore,
                isLoadingMore: true
            )
        }
        
        do {
            let nextPage = try await userService.fetchUsers(
                page: currentPage,
                pageSize: config.pageSize
            )
            
            guard !Task.isCancelled else { return }
            
            if trigger != .pagination {
                cachedUsers.removeAll()
            }
            
            cachedUsers.append(contentsOf: nextPage)
            currentPage += 1
            canLoadMore = nextPage.count == config.pageSize
            
            updateLoadedState(isLoadingMore: false)
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed(message: userFacingMessage(from: error))
        }
    }
    
    private func updateLoadedState(isLoadingMore: Bool) {
        guard !cachedUsers.isEmpty else {
            state = .empty
            return
        }
        
        state = .loaded(
            users: cachedUsers,
            canLoadMore: canLoadMore,
            isLoadingMore: isLoadingMore
        )
    }
    
    private func userFacingMessage(from error: Error) -> String {
        if let serviceError = error as? UserServiceError {
            return serviceError.localizedDescription
        }
        
        if let urlError = error as? URLError {
            return urlError.localizedDescription
        }
        
        return "Something unexpected happened. Please try again."
    }
}
