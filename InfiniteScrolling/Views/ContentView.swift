//
//  ContentView 2.swift
//  InfiniteScrolling
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = UserViewModel(
        userService: UserService()
    )
    
    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Users")
        }
        .task {
            viewModel.loadInitialIfNeeded()
        }
    }
    
    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            loadingList
        case .refreshing(let current):
            userList(
                users: current,
                canLoadMore: true,
                isLoadingMore: false
            )
        case .loaded(let users, let canLoadMore, let isLoadingMore):
            userList(
                users: users,
                canLoadMore: canLoadMore,
                isLoadingMore: isLoadingMore
            )
        case .empty:
            refreshableContainer {
                EmptyStateView(
                    title: "No users yet",
                    message: "Pull to refresh or tap below to request the first page.",
                    actionTitle: "Load users",
                    action: { viewModel.retry() }
                )
            }
        case .failed(let message):
            refreshableContainer {
                ErrorStateView(
                    message: message,
                    retry: { viewModel.retry() }
                )
            }
        }
    }
    
    private var loadingList: some View {
        List {
            ForEach(0..<6) { _ in
                SkeletonRowView()
                    .redacted(reason: .placeholder)
            }
        }
        .listStyle(.plain)
        .disabled(true)
    }
    
    private func userList(
        users: [User],
        canLoadMore: Bool,
        isLoadingMore: Bool
    ) -> some View {
        List {
            ForEach(users) { user in
                UserRowView(user: user)
                    .onAppear {
                        viewModel.loadMoreContentIfNeeded(currentItem: user)
                    }
            }
            
            if isLoadingMore {
                loadingFooter
            } else if !canLoadMore && !users.isEmpty {
                endOfListFooter
            }
        }
        .listStyle(.plain)
        .refreshable {
            await viewModel.refresh()
        }
    }
    
    private var loadingFooter: some View {
        HStack {
            Spacer()
            ProgressView("Loading more…")
                .padding(.vertical)
            Spacer()
        }
        .listRowSeparator(.hidden)
    }
    
    private var endOfListFooter: some View {
        HStack {
            Spacer()
            Label("You’re all caught up", systemImage: "checkmark.seal")
                .foregroundColor(.secondary)
                .padding(.vertical, 8)
            Spacer()
        }
        .listRowSeparator(.hidden)
    }
    
    private func refreshableContainer<Content: View>(
        @ViewBuilder content: () -> Content
    ) -> some View {
        ScrollView {
            content()
                .frame(maxWidth: .infinity, minHeight: 400)
        }
        .refreshable {
            await viewModel.refresh()
        }
    }
}

#Preview {
    ContentView()
}
