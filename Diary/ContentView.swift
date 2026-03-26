//
//  ContentView.swift
//  Diary
//
//  Created by Stanley Darmawan on 17/3/2026.
//

import SwiftUI
import PhotosUI
import SwiftData

struct ContentView: View {
    
    // MARK: - SwiftData
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \StoredPhoto.date, order: .reverse)
    private var storedPhotos: [StoredPhoto]
    
    // MARK: - UI State
    @State private var selectedPhotos: [PhotoItem] = []
    @State private var tappedPhoto: PhotoItem?
    @State private var pickerItems: [PhotosPickerItem] = []
    
    var body: some View {
        NavigationStack {
            VStack {
                
                // MARK: - Picker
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
                    }
                }
                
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
                                }
                            }
                        }
                    }
                    .padding(.bottom)
                }
            }
            .navigationTitle("My Photos")
            
            // MARK: - Save Button
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        saveSelectedPhotos()
                    } label: {
                        Image(systemName: "square.and.arrow.down")
                    }
                    .disabled(selectedPhotos.isEmpty)
                }
            }
            
            // MARK: - Fullscreen photo
            .fullScreenCover(item: $tappedPhoto) { photo in
                FullScreenPhotoView(photo: photo)
            }
        }
    }
    
    // MARK: - Merge persisted + selected
    private var allPhotos: [PhotoItem] {
        selectedPhotos + persistedPhotoItems
    }
    
    private var persistedPhotoItems: [PhotoItem] {
        storedPhotos.compactMap { stored -> PhotoItem? in
            guard let image = UIImage(data: stored.imageData) else { return nil }
            
            return PhotoItem(
                image: image,
                date: stored.date
            )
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
                        date: photo.date
                    )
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
}


#Preview {
    ContentView()
}
