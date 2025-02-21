//
//  InfiniteScrollingTests.swift
//  InfiniteScrollingTests
//

import Foundation
import Testing

@testable import InfiniteScrolling

final class MockUserService: UserServiceProtocol {
    var responses: [[User]] = []
    var shouldReturnError = false
    var error: Error = URLError(.notConnectedToInternet)
    private(set) var parameters: [(page: Int, size: Int)] = []
    
    func fetchUsers(page: Int, pageSize: Int) async throws -> [User] {
        parameters.append((page, pageSize))
        
        if shouldReturnError {
            throw error
        }
        
        if !responses.isEmpty {
            return responses.removeFirst()
        }
        
        return []
    }
}

@MainActor
struct UserViewModelTests {
    private var viewModel: UserViewModel
    private var mockService: MockUserService
    
    init() {
        mockService = MockUserService()
        viewModel = UserViewModel(
            userService: mockService,
            paginationConfig: PaginationConfig(
                initialPage: 1,
                pageSize: 2,
                prefetchThreshold: 1
            )
        )
    }
    
    @Test("Refresh loads first page and sets loaded state")
    func refreshLoadsUsers() async {
        mockService.responses = [[createTestUser(id: "1")]]
        
        await viewModel.refresh()
        
        guard case let .loaded(users, canLoadMore, _) = viewModel.state else {
            Issue.record("Expected loaded state")
            return
        }
        
        #expect(users.count == 1)
        #expect(canLoadMore == false)
        #expect(mockService.parameters.first?.page == 1)
    }
    
    @Test("Pagination appends new users when threshold reached")
    func paginationAppendsUsers() async {
        mockService.responses = [
            [createTestUser(id: "1"), createTestUser(id: "2")],
            [createTestUser(id: "3")]
        ]
        
        await viewModel.refresh()
        guard case let .loaded(users, _, _) = viewModel.state else {
            Issue.record("Expected loaded state after refresh")
            return
        }
        
        let paginationTask = viewModel.loadMoreContentIfNeeded(currentItem: users.last!)
        await paginationTask?.value
        
        guard case let .loaded(updatedUsers, canLoadMore, _) = viewModel.state else {
            Issue.record("Expected loaded state after pagination")
            return
        }
        
        #expect(updatedUsers.count == 3)
        #expect(canLoadMore == false)
        #expect(mockService.parameters.count == 2)
    }
    
    @Test("Stops requesting once API returns empty page")
    func stopsAfterEmptyPage() async {
        mockService.responses = [
            [createTestUser(id: "1"), createTestUser(id: "2")],
            []
        ]
        
        await viewModel.refresh()
        
        guard case let .loaded(users, _, _) = viewModel.state else {
            Issue.record("Expected loaded state")
            return
        }
        
        let firstPaginationTask = viewModel.loadMoreContentIfNeeded(currentItem: users.last!)
        await firstPaginationTask?.value
        
        let secondPaginationTask = viewModel.loadMoreContentIfNeeded(currentItem: users.last!)
        await secondPaginationTask?.value
        
        #expect(mockService.parameters.count == 2)
    }
    
    @Test("Failures map to failed state with friendly copy")
    func failureSetsFailedState() async {
        mockService.shouldReturnError = true
        mockService.error = UserServiceError.invalidStatusCode(500)
        
        await viewModel.refresh()
        
        guard case let .failed(message) = viewModel.state else {
            Issue.record("Expected failed state")
            return
        }
        
        #expect(message.contains("500"))
    }
    
    @Test("Retry recovers after an error")
    func retryRecoversAfterFailure() async {
        mockService.shouldReturnError = true
        await viewModel.refresh()
        mockService.shouldReturnError = false
        mockService.responses = [[createTestUser(id: "1")]]
        
        let task = viewModel.retry()
        await task?.value
        
        guard case let .loaded(users, _, _) = viewModel.state else {
            Issue.record("Expected loaded state after retry")
            return
        }
        
        #expect(users.count == 1)
    }
    
    @Test("Flag rendering stays correct")
    func flagRendering() {
        #expect(createTestUser(id: "1", nat: "XK").flag == "🇽🇰")
        #expect(createTestUser(id: "2", nat: "AL").flag == "🇦🇱")
        #expect(createTestUser(id: "3", nat: "ch").flag == "🇨🇭")
        #expect(createTestUser(id: "4", nat: "").flag.isEmpty)
    }
    
    private func createTestUser(id: String, nat: String = "AL") -> User {
        User(
            gender: "male",
            name: Name(title: "Mr", first: "Test", last: "User"),
            location: Location(city: "TestCity", country: "TestCountry"),
            email: "test@example.com",
            login: Login(uuid: id, username: "testuser"),
            picture: Picture(large: "", medium: "", thumbnail: ""),
            nat: nat
        )
    }
}
