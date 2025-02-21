//
//  UserRowView.swift
//  InfiniteScrolling
//

import SwiftUI

struct UserRowView: View {
    let user: User
    
    var body: some View {
        HStack(spacing: 16) {
            CachedAsyncImage(url: user.picture.medium)
                .frame(width: 60, height: 60)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.gray.opacity(0.3), lineWidth: 1))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(user.name.full)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Text(user.email)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                HStack {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.caption2)
                    Text("\(user.flag) \(user.location.city), \(user.location.country)")
                        .font(.caption2)
                }
                .foregroundColor(.blue)
            }
        }
        .padding(.vertical, 4)
    }
}
