//
//  Item.swift
//  firstapple
//
//  Created by Aslı Arslan on 19/4/26.
//


import Foundation
import SwiftUI

enum Priority: String, Codable, CaseIterable, Identifiable {
    case high   = "Yüksek"
    case medium = "Orta"
    case low    = "Düşük"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .low:    return Color(red: 0.20, green: 0.78, blue: 0.35)
        case .medium: return Color(red: 1.00, green: 0.58, blue: 0.00)
        case .high:   return Color(red: 1.00, green: 0.23, blue: 0.19)
        }
    }

    var sfSymbol: String {
        switch self {
        case .low:    return "arrow.down.circle"
        case .medium: return "minus.circle"
        case .high:   return "exclamationmark.circle.fill"
        }
    }

    var sortValue: Int {
        switch self { case .high: return 0; case .medium: return 1; case .low: return 2 }
    }
}

enum SortOption: String, CaseIterable, Identifiable {
    case date     = "Tarihe Göre"
    case priority = "Öneme Göre"
    var id: String { rawValue }
}

struct Task: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var notes: String = ""
    var dueDate: Date
    var priority: Priority
    var isCompleted: Bool = false
    var createdAt: Date = Date()
}
