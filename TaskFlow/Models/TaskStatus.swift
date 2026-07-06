//
//  TaskStatus.swift
//  TaskFlow
//
//  Created by Adolfo Gerard Montilla Gonzalez on 06-07-26.
//

import SwiftUI

enum TaskStatus: String, CaseIterable, Codable, Hashable
{
    case pending
    case inProgress
    case completed
    case archived

    var displayName: String
    {
        switch self
        {
        case .pending:
            "Pending"
        case .inProgress:
            "In Progress"
        case .completed:
            "Completed"
        case .archived:
            "Archived"
        }
    }

    var systemImage: String
    {
        switch self
        {
        case .pending:
            "circle"
        case .inProgress:
            "clock"
        case .completed:
            "checkmark.circle"
        case .archived:
            "archivebox"
        }
    }

    var tint: Color
    {
        switch self
        {
        case .pending:
            .orange
        case .inProgress:
            .blue
        case .completed:
            .green
        case .archived:
            .gray
        }
    }
}
