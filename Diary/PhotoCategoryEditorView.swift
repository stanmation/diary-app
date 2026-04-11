//
//  PhotoCategoryEditorView.swift
//  Diary
//
//  Created by Stanley Darmawan on 11/4/2026.
//

import SwiftUI
import SwiftData

struct PhotoCategoryEditorView: View {
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext
    
    let photo: StoredPhoto
    @State private var selectedCategories: Set<Category> = []
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Photo Preview
                if let uiImage = UIImage(data: photo.imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                
                // Categories Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Assign Categories")
                        .font(.headline)
                    
                    VStack(spacing: 12) {
                        ForEach(Category.allCases, id: \.self) { category in
                            HStack(spacing: 12) {
                                Image(systemName: selectedCategories.contains(category) ? "checkmark.square.fill" : "square")
                                    .foregroundColor(selectedCategories.contains(category) ? category.color : .gray)
                                    .font(.system(size: 20))
                                
                                Label(category.displayName, systemImage: category.icon)
                                    .font(.body)
                                
                                Spacer()
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if selectedCategories.contains(category) {
                                    selectedCategories.remove(category)
                                } else {
                                    selectedCategories.insert(category)
                                }
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(selectedCategories.contains(category) ? category.color.opacity(0.1) : Color.gray.opacity(0.05))
                            .cornerRadius(8)
                        }
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(12)
                
                Spacer()
                
                // Save Button
                Button(action: saveCategories) {
                    Text("Save")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }
            .padding()
            .navigationTitle("Edit Categories")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                selectedCategories = Set(photo.categories)
            }
        }
    }
    
    private func saveCategories() {
        photo.categories = Array(selectedCategories).sorted { $0.displayName < $1.displayName }
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    PhotoCategoryEditorView(photo: StoredPhoto(imageData: Data(), date: Date()))
        .modelContainer(for: StoredPhoto.self, inMemory: true)
}
