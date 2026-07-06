//
//  TaskPriority.swift
//  TaskFlow
//
//  Created by Adolfo Gerard Montilla Gonzalez on 06-07-26.
//

import SwiftUI

enum TaskPriority: String, CaseIterable, Codable, Hashable
{
    case low
    case normal
    case high

    var displayName: String
    {
        rawValue.capitalized
    }

    var systemImage: String
    {
        switch self
        {
        case .low:
            "arrow.down.circle"
        case .normal:
            "minus.circle"
        case .high:
            "exclamationmark.circle"
        }
    }

    var tint: Color
    {
        switch self
        {
        case .low:
            .blue
        case .normal:
            .green
        case .high:
            .red
        }
    }
}
