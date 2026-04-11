//
//  TimelineDetailView.swift
//  Diary
//
//  Created by Stanley Darmawan on 11/4/2026.
//

import SwiftUI
import PhotosUI
import SwiftData

struct TimelineDetailView: View {
    
    // MARK: - SwiftData
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let timeline: Timeline
    
    // MARK: - UI State
    @State private var selectedPhotos: [PhotoItem] = []
    @State private var tappedPhoto: PhotoItem?
    @State private var tappedStoredPhotoId: UUID?
    @State private var pickerItems: [PhotosPickerItem] = []
    @State private var showingCategoryEditor = false
    @State private var showingPhotoPreview = false
    @State private var showingDeleteConfirmation = false
    
    var body: some View {
        VStack {
            
            // MARK: - Picker
            HStack {
                PhotosPicker(
                    selection: $pickerItems,
                    maxSelectionCount: 10,
                    matching: .images
                ) {
                    Text("Select Photos")
                        .padding()
                        .background(Color.blue.opacity(0.2))
                        .cornerRadius(10)
                }
                .onChange(of: pickerItems) { _, newItems in
                    Task {
                        await loadSelectedPhotos(items: newItems)
                        showingPhotoPreview = !selectedPhotos.isEmpty
                    }
                }
                
                Spacer()
                
                // Category Badge
                Label(timeline.category.displayName, systemImage: timeline.category.icon)
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(timeline.category.color)
                    .cornerRadius(8)
            }
            .padding()
            
            // MARK: - Timeline
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 24) {
                    ForEach(groupedByYear(), id: \.year) { section in
                        
                        Text(String(section.year))
                            .font(.title2.bold())
                            .padding(.horizontal)
                            .padding(.top, 16)
                        
                        ForEach(section.photos) { photo in
                            PhotoRow(photo: photo) { tapped in
                                tappedPhoto = tapped
                                tappedStoredPhotoId = getStoredPhoto(for: tapped)?.id
                            }
                        }
                    }
                }
                .padding(.bottom)
            }
        }
        .navigationTitle(timeline.name)
        
        // MARK: - Toolbar
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                HStack(spacing: 12) {
                    Button {
                        saveSelectedPhotos()
                    } label: {
                        Image(systemName: "square.and.arrow.down")
                    }
                    .disabled(selectedPhotos.isEmpty)
                    
                    Button(role: .destructive) {
                        showingDeleteConfirmation = true
                    } label: {
                        Image(systemName: "trash")
                    }
                }
            }
        }
        .confirmationDialog(
            "Delete Timeline",
            isPresented: $showingDeleteConfirmation,
            presenting: timeline
        ) { _ in
            Button("Delete", role: .destructive) {
                deleteTimeline()
            }
        } message: { timeline in
            Text("Are you sure you want to delete '\(timeline.name)'? This action cannot be undone.")
        }
        
        // MARK: - Fullscreen photo
        .fullScreenCover(item: $tappedPhoto) { photo in
            FullScreenPhotoView(photo: photo) {
                showingCategoryEditor = true
            }
        }
        .sheet(isPresented: $showingCategoryEditor) {
            if let storedPhotoId = tappedStoredPhotoId,
               let storedPhoto = timeline.photos.first(where: { $0.id == storedPhotoId }) {
                PhotoCategoryEditorView(photo: storedPhoto)
            }
        }
        .sheet(isPresented: $showingPhotoPreview) {
            SelectedPhotosPreviewView(selectedPhotos: $selectedPhotos) {
                saveSelectedPhotos()
            }
        }
    }
    
    // MARK: - Merge persisted + selected
    private var allPhotos: [PhotoItem] {
        selectedPhotos + persistedPhotoItems
    }
    
    private var persistedPhotoItems: [PhotoItem] {
        timeline.photos.compactMap { stored -> PhotoItem? in
            guard let image = UIImage(data: stored.imageData) else { return nil }
            
            return PhotoItem(
                image: image,
                date: stored.date
            )
        }
    }
    
    // Mapping from PhotoItem date/content to StoredPhoto
    private func getStoredPhoto(for photoItem: PhotoItem) -> StoredPhoto? {
        return timeline.photos.first { stored in
            stored.date.timeIntervalSince1970 == photoItem.date.timeIntervalSince1970
        }
    }
    
    // MARK: - Group by Year
    private func groupedByYear() -> [(year: Int, photos: [PhotoItem])] {
        let calendar = Calendar.current
        
        let grouped = Dictionary(grouping: allPhotos) { photo in
            calendar.component(.year, from: photo.date)
        }
        
        return grouped.map { ($0.key, $0.value) }
                      .sorted { $0.year > $1.year }
    }
    
    // MARK: - Load from PhotosPicker
    private func loadSelectedPhotos(items: [PhotosPickerItem]) async {
        var temp: [PhotoItem] = []
        
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self),
               let uiImage = UIImage(data: data) {
                
                let date = extractDate(from: data) ?? Date()
                
                let photo = PhotoItem(
                    image: uiImage,
                    date: date
                )
                
                temp.append(photo)
            }
        }
        
        selectedPhotos = temp
    }
    
    // MARK: - Save to SwiftData
    private func saveSelectedPhotos() {
        Task {
            for photo in selectedPhotos {
                if let data = photo.image.jpegData(compressionQuality: 0.8) {
                    let stored = StoredPhoto(
                        imageData: data,
                        date: photo.date,
                        timeline: timeline
                    )
                    stored.categories = photo.categories
                    modelContext.insert(stored)
                }
            }
            
            try? modelContext.save()
            
            // Clear in-memory photos to avoid duplication
            selectedPhotos.removeAll()
        }
    }
    
    // MARK: - Metadata helpers
    private func extractDate(from data: Data) -> Date? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let metadata = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [String: Any],
              let exif = metadata[kCGImagePropertyExifDictionary as String] as? [String: Any],
              let dateString = exif[kCGImagePropertyExifDateTimeOriginal as String] as? String
        else { return nil }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy:MM:dd HH:mm:ss"
        return formatter.date(from: dateString)
    }
    
    // MARK: - Delete Timeline
    private func deleteTimeline() {
        modelContext.delete(timeline)
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    let timeline = Timeline(name: "My Photos")
    TimelineDetailView(timeline: timeline)
        .modelContainer(for: Timeline.self, inMemory: true)
}
