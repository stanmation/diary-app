//
//  PhotoRow.swift
//  Diary
//
//  Created by Stanley Darmawan on 26/3/2026.
//

import SwiftUI

struct PhotoRow: View {
    let photo: PhotoItem
    let onTap: (PhotoItem) -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            
            // Timeline indicator
            VStack {
                Circle()
                    .frame(width: 10, height: 10)
                Rectangle()
                    .frame(width: 2)
                    .foregroundColor(.gray.opacity(0.3))
            }
            
            VStack(alignment: .leading) {
                Image(uiImage: photo.image)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 200)
                    .cornerRadius(10)
                    .onTapGesture {
                        onTap(photo)
                    }
                
                Text(formattedDate(photo.date))
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
