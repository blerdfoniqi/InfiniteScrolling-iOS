//
//  ImageLoader.swift
//  InfiniteScrolling
//

import UIKit
import Combine

enum RemoteImageState: Equatable {
    case idle
    case loading
    case loaded(UIImage)
    case failed
    
    var image: UIImage? {
        if case let .loaded(image) = self {
            return image
        }
        return nil
    }
}

actor RemoteImageFetcher {
    private let session: URLSession
    
    init(session: URLSession = .shared) {
        self.session = session
    }
    
    func fetchData(from url: URL, retries: Int) async throws -> Data {
        do {
            let (data, _) = try await session.data(from: url)
            return data
        } catch {
            guard retries > 0 else { throw error }
            try await Task.sleep(nanoseconds: 300_000_000)
            return try await fetchData(from: url, retries: retries - 1)
        }
    }
}

@MainActor
final class ImageLoader: ObservableObject {
    @Published private(set) var state: RemoteImageState = .idle
    
    private let urlString: String
    private let fetcher: RemoteImageFetcher
    
    init(url: String, session: URLSession = .shared) {
        self.urlString = url
        self.fetcher = RemoteImageFetcher(session: session)
    }
    
    func load() async {
        if let cached = ImageCacheManager.shared.get(forKey: urlString) {
            state = .loaded(cached)
            return
        }
        
        guard let url = URL(string: urlString) else {
            state = .failed
            return
        }
        
        if case .loading = state {
            return
        }
        
        state = .loading
        
        do {
            let data = try await fetcher.fetchData(from: url, retries: 2)
            guard let downloadedImage = UIImage(data: data) else {
                state = .failed
                return
            }
            
            ImageCacheManager.shared.set(downloadedImage, forKey: urlString)
            state = .loaded(downloadedImage)
        } catch {
            if Task.isCancelled { return }
            state = .failed
        }
    }
}
