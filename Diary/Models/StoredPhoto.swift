//
//  StoredPhoto.swift
//  Diary
//
//  Created by Stanley Darmawan on 25/3/2026.
//

import SwiftData
import SwiftUI

@Model
class StoredPhoto {
    var id: UUID
    var imageData: Data
    var date: Date
    var timeline: Timeline?
    var categories: [Category] = []
    
    init(imageData: Data, date: Date, timeline: Timeline? = nil) {
        self.id = UUID()
        self.imageData = imageData
        self.date = date
        self.timeline = timeline
        self.categories = []
    }
}
