//
//  ImageCacheManager.swift
//  InfiniteScrolling
//

import Foundation
import UIKit

class ImageCacheManager {
    static let shared = ImageCacheManager()
    
    // NSCache is thread-safe by default
    private let cache = NSCache<NSString, UIImage>()
    
    private init() {
        // Configure limits to prevent memory warnings
        cache.countLimit = 200 // Store up to 200 images
        cache.totalCostLimit = 1024 * 1024 * 100 // 100 MB limit
    }
    
    func get(forKey key: String) -> UIImage? {
        return cache.object(forKey: key as NSString)
    }
    
    func set(_ image: UIImage, forKey key: String) {
        cache.setObject(image, forKey: key as NSString)
    }
}
