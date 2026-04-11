//
//  Timeline.swift
//  Diary
//
//  Created by Stanley Darmawan on 11/4/2026.
//

import SwiftData
import SwiftUI

@Model
final class Timeline {
    var id: UUID
    var name: String
    var category: Category
    var createdDate: Date
    @Relationship(deleteRule: .cascade, inverse: \StoredPhoto.timeline)
    var photos: [StoredPhoto] = []
    
    init(name: String, category: Category = .fitness) {
        self.id = UUID()
        self.name = name
        self.category = category
        self.createdDate = Date()
    }
}
