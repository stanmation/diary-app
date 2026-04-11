//
//  Category.swift
//  Diary
//
//  Created by Stanley Darmawan on 11/4/2026.
//

import SwiftUI

enum Category: String, CaseIterable, Codable {
    case fitness = "Fitness"
    case partnerVisa = "Partner Visa"
    case wedding = "Wedding"
    
    var displayName: String {
        self.rawValue
    }
    
    var color: Color {
        switch self {
        case .fitness:
            return Color.green
        case .partnerVisa:
            return Color.blue
        case .wedding:
            return Color.pink
        }
    }
    
    var icon: String {
        switch self {
        case .fitness:
            return "figure.walk"
        case .partnerVisa:
            return "heart.fill"
        case .wedding:
            return "rings.2"
        }
    }
}
