//
//  SkeletonRowView.swift
//  InfiniteScrolling
//

import SwiftUI

struct SkeletonRowView: View {
    var body: some View {
        HStack(spacing: 16) {
            Circle()
                .fill(gradient)
                .frame(width: 60, height: 60)
            
            VStack(alignment: .leading, spacing: 8) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(gradient)
                    .frame(height: 16)
                    .frame(maxWidth: .infinity)
                
                RoundedRectangle(cornerRadius: 8)
                    .fill(gradient)
                    .frame(height: 12)
                    .frame(maxWidth: 180)
                
                RoundedRectangle(cornerRadius: 8)
                    .fill(gradient)
                    .frame(height: 12)
                    .frame(maxWidth: 140)
            }
        }
        .redacted(reason: .placeholder)
    }
    
    private var gradient: LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.gray.opacity(0.3),
                Color.gray.opacity(0.15),
                Color.gray.opacity(0.3)
            ]),
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}

