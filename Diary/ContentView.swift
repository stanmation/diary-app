//
//  ContentView.swift
//  Diary
//
//  Created by Stanley Darmawan on 17/3/2026.
//

import SwiftUI
import PhotosUI

struct ContentView: View {
    @State private var selectedItems: [PhotosPickerItem] = []
    @State private var photos: [PhotoItem] = []
    @State private var tappedPhoto: PhotoItem? = nil
    
    // Group photos by year
    var photosByYear: [(year: Int, photos: [PhotoItem])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: photos) { photo in
            calendar.component(.year, from: photo.date)
        }
        
        // Sort by year descending
        return grouped.map { ($0.key, $0.value) }
                      .sorted { $0.year > $1.year }
    }
    
    var body: some View {
        VStack {
            PhotosPicker(
                selection: $selectedItems,
                maxSelectionCount: 10,
                matching: .images
            ) {
                Text("Pick Photos")
            }
            .onChange(of: selectedItems) { _, _ in
                Task {
                    await loadPhotos()
                }
            }
            
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 24) {
                    ForEach(photosByYear, id:\.year) { section in
                        // Year header
                        Text(String(section.year))
                            .font(.title2.bold())
                            .padding(.horizontal)
                            .padding(.top, 16)
                        
                        ForEach(section.photos) { photo in
                            PhotoRow(photo: photo) { tappedPhoto in
                                self.tappedPhoto = tappedPhoto
                            }
                        }
                    }
                }
                .padding(.bottom)
            }
            .fullScreenCover(item: $tappedPhoto) { photo in
                FullScreenPhotoView(photo: photo)
            }
        }
    }
    
    func loadPhotos() async {
        var tempPhotos: [PhotoItem] = []
        
        for item in selectedItems {
            guard let data = try? await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data),
                  let source = CGImageSourceCreateWithData(data as CFData, nil),
                  let metadata = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [String: Any]
            else { continue }
            
            let date = extractDate(from: metadata) ?? Date()
            
            tempPhotos.append(PhotoItem(image: image, date: date))
        }
        
        // Sort by date (latest first)
        photos = tempPhotos.sorted { $0.date > $1.date }
    }
    
    func extractDate(from metadata: [String: Any]) -> Date? {
        if let exif = metadata[kCGImagePropertyExifDictionary as String] as? [String: Any],
           let dateString = exif[kCGImagePropertyExifDateTimeOriginal as String] as? String {
            
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy:MM:dd HH:mm:ss"
            return formatter.date(from: dateString)
        }
        
        return nil
    }
}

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

struct FullScreenPhotoView: View {
    let photo: PhotoItem
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.ignoresSafeArea()
            
            Image(uiImage: photo.image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.largeTitle)
                    .foregroundColor(.white)
                    .padding()
            }
        }
    }
}

#Preview {
    ContentView()
}
