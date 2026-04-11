//
//  PhotoItem.swift
//  Diary
//
//  Created by Stanley Darmawan on 19/3/2026.
//

import Foundation
import UIKit

struct PhotoItem: Identifiable {
    let id = UUID()
    let image: UIImage
    let date: Date
    var categories: [Category] = []
}
