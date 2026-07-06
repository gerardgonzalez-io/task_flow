//
//  Tasks.swift
//  TaskFlow
//
//  Created by Adolfo Gerard Montilla Gonzalez on 06-07-26.
//

import Foundation
import SwiftData

@Model
final class TaskItem
{
    @Attribute(.unique) var id: UUID
    var title: String
    var notes: String?
    var status: TaskStatus
    var priority: TaskPriority
    var dueDate: Date?
    var reminderDate: Date?
    var createdAt: Date
    var updatedAt: Date
    var completedAt: Date?
    var source: TaskSource

    init(
        id: UUID = UUID(),
        title: String,
        notes: String? = nil,
        status: TaskStatus = .pending,
        priority: TaskPriority = .normal,
        dueDate: Date? = nil,
        reminderDate: Date? = nil,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        completedAt: Date? = nil,
        source: TaskSource = .manual
    )
    {
        self.id = id
        self.title = title
        self.notes = notes
        self.status = status
        self.priority = priority
        self.dueDate = dueDate
        self.reminderDate = reminderDate
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.completedAt = completedAt
        self.source = source
    }

    func markCompleted(on date: Date = .now)
    {
        status = .completed
        completedAt = date
        updatedAt = date
    }
}

extension TaskItem
{
    static var sample: TaskItem
    {
        sampleData[0]
    }

    static var voiceSample: TaskItem
    {
        sampleData[2]
    }

    static var completedSample: TaskItem
    {
        sampleData[3]
    }

    static var sampleData: [TaskItem]
    {
        [
            TaskItem(
                title: "Plan weekly priorities",
                notes: "Choose the three most important tasks for this week.",
                priority: .high,
                dueDate: .now.addingTimeInterval(60 * 60 * 24),
                reminderDate: .now.addingTimeInterval(60 * 60 * 8),
                source: .manual
            ),
            TaskItem(
                title: "Send project update",
                notes: "Captured by voice after the morning meeting.",
                priority: .normal,
                dueDate: .now.addingTimeInterval(60 * 60 * 4),
                reminderDate: .now.addingTimeInterval(60 * 60 * 2),
                source: .voice
            ),
            TaskItem(
                title: "Review app ideas",
                notes: "Turn quick notes into clear next steps.",
                status: .inProgress,
                priority: .normal,
                source: .voice
            ),
            TaskItem(
                title: "Buy groceries",
                status: .completed,
                priority: .low,
                completedAt: .now.addingTimeInterval(-60 * 60),
                source: .shortcut
            ),
            TaskItem(
                title: "Schedule dentist appointment",
                notes: "Call during lunch break.",
                priority: .normal,
                reminderDate: .now.addingTimeInterval(60 * 60 * 24 * 2),
                source: .manual
            )
        ]
    }
}
