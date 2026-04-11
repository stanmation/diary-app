//
//  SelectedPhotosPreviewView.swift
//  Diary
//
//  Created by Stanley Darmawan on 11/4/2026.
//

import SwiftUI

struct SelectedPhotosPreviewView: View {
    @Environment(\.dismiss) var dismiss
    @Binding var selectedPhotos: [PhotoItem]
    let onSave: () -> Void
    
    @State private var selectedPhotoIndex: Int = 0
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            Text("Review Photos")
                .font(.title2.bold())
                .frame(maxWidth: .infinity, alignment: .center)
                .padding()
            
            // Scrollable Content
            ScrollView {
                VStack(spacing: 16) {
                    // Photo Display
                    if !selectedPhotos.isEmpty {
                        Image(uiImage: selectedPhotos[selectedPhotoIndex].image)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 250)
                            .clipped()
                            .cornerRadius(12)
                        
                        // Photo Counter
                        Text("Photo \(selectedPhotoIndex + 1) of \(selectedPhotos.count)")
                            .font(.caption)
                            .foregroundColor(.gray)
                        
                        // Categories Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Assign Categories")
                                .font(.headline)
                                .lineLimit(1)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            
                            VStack(alignment: .leading, spacing: 10) {
                                ForEach(Category.allCases, id: \.self) { category in
                                    HStack(spacing: 12) {
                                        Image(systemName: selectedPhotos[selectedPhotoIndex].categories.contains(category) ? "checkmark.square.fill" : "square")
                                            .foregroundColor(selectedPhotos[selectedPhotoIndex].categories.contains(category) ? category.color : .gray)
                                            .font(.system(size: 18))
                                            .frame(width: 24)
                                        
                                        Label(category.displayName, systemImage: category.icon)
                                            .font(.body)
                                        
                                        Spacer()
                                    }
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        toggleCategory(category, forPhotoAt: selectedPhotoIndex)
                                    }
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 12)
                                    .background(selectedPhotos[selectedPhotoIndex].categories.contains(category) ? category.color.opacity(0.1) : Color.gray.opacity(0.05))
                                    .cornerRadius(8)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .background(Color(.systemBackground))
                        .cornerRadius(12)
                        
                        // Navigation Buttons
                        HStack(spacing: 12) {
                            if selectedPhotoIndex > 0 {
                                Button(action: { selectedPhotoIndex -= 1 }) {
                                    Label("Previous", systemImage: "chevron.left")
                                        .lineLimit(1)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.gray.opacity(0.2))
                                        .cornerRadius(8)
                                }
                            }
                            
                            if selectedPhotoIndex < selectedPhotos.count - 1 {
                                Button(action: { selectedPhotoIndex += 1 }) {
                                    Label("Next", systemImage: "chevron.right")
                                        .lineLimit(1)
                                        .frame(maxWidth: .infinity)
                                        .padding()
                                        .background(Color.blue)
                                        .foregroundColor(.white)
                                        .cornerRadius(8)
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            
            Divider()
                .padding(.vertical, 8)
            
            // Action Buttons
            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .lineLimit(1)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 12)
                    .background(Color.gray.opacity(0.2))
                    .cornerRadius(8)
                    
                    Button("Skip") {
                        // Clear all categories for all photos and save
                        for i in 0..<selectedPhotos.count {
                            selectedPhotos[i].categories = []
                        }
                        onSave()
                        dismiss()
                    }
                    .lineLimit(1)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 12)
                    .background(Color.orange.opacity(0.2))
                    .foregroundColor(.orange)
                    .cornerRadius(8)
                    
                    Button("Save") {
                        onSave()
                        dismiss()
                    }
                    .lineLimit(1)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 12)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                
                Text("Skip to save all photos without categories")
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .lineLimit(2)
            }
            .padding()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .presentationDetents([.large])
    }
    
    private func toggleCategory(_ category: Category, forPhotoAt index: Int) {
        if selectedPhotos[index].categories.contains(category) {
            selectedPhotos[index].categories.removeAll { $0 == category }
        } else {
            selectedPhotos[index].categories.append(category)
        }
    }
}

#Preview {
    @State var photos = [PhotoItem(image: UIImage(systemName: "photo")!, date: Date())]
    return SelectedPhotosPreviewView(selectedPhotos: $photos, onSave: {})
}
