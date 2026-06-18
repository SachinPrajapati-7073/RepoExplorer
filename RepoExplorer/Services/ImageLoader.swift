//
//  ImageLoader.swift
//  RepoExplorer
//
//  Created by dev on 18/06/26.
//

// Singleton Class
import SwiftUI

actor ImageLoader {
    static let shared = ImageLoader()
    private let cache = NSCache<NSString, UIImage>()
    private init() {
        cache.countLimit = 200
        cache.totalCostLimit = 50 * 1024 * 1024
    }
    
    // Get Image Function
    func image(for urlString: String) async -> UIImage? {
        
        let key = NSString(string: urlString)
        if let cached = cache.object(forKey: key) {
            return cached
        }
        
        guard let url = URL(string: urlString) else { return nil }
        
        guard let (data, _) = try? await URLSession.shared.data(from: url),
              let image = UIImage(data: data)
        else { return nil }
        
        cache.setObject(image, forKey: key, cost: data.count)
        return image
    }
}

// MARK: - CachedAsyncImage View
struct CachedAsyncImage: View {
    
    let url: URL?
    var size: CGFloat = 44
    
    @State private var image: UIImage?
    
    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                // Placeholder while loading or on failure.
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.secondary)
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .task(id: url) {
            guard let urlString = url?.absoluteString else { return }
            image = await ImageLoader.shared.image(for: urlString)
        }
    }
}
