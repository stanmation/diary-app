//
//  FullScreenPhotoView.swift
//  Diary
//
//  Created by Stanley Darmawan on 26/3/2026.
//

import SwiftUI

struct FullScreenPhotoView: View {
    let photo: PhotoItem
    var onEditTapped: (() -> Void)?
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()
            
            VStack {
                Image(uiImage: photo.image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            
            VStack(alignment: .trailing, spacing: 16) {
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.largeTitle)
                        .foregroundColor(.white)
                        .padding()
                }
                
                if onEditTapped != nil {
                    Button(action: {
                        onEditTapped?()
                        dismiss()
                    }) {
                        Image(systemName: "pencil.circle.fill")
                            .font(.largeTitle)
                            .foregroundColor(.blue)
                            .padding()
                    }
                }
                
                Spacer()
            }
        }
    }
}
