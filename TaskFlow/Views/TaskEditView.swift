//
//  TaskEditView.swift
//  TaskFlow
//
//  Created by Adolfo Gerard Montilla Gonzalez on 06-07-26.
//

import SwiftData
import SwiftUI

struct TaskEditView: View
{
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let task: TaskItem

    @State private var title: String
    @State private var notes: String
    @State private var status: TaskStatus
    @State private var priority: TaskPriority
    @State private var hasDueDate: Bool
    @State private var dueDate: Date
    @State private var hasReminder: Bool
    @State private var reminderDate: Date

    private var canSave: Bool
    {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(task: TaskItem)
    {
        self.task = task
        _title = State(initialValue: task.title)
        _notes = State(initialValue: task.notes ?? "")
        _status = State(initialValue: task.status)
        _priority = State(initialValue: task.priority)
        _hasDueDate = State(initialValue: task.dueDate != nil)
        _dueDate = State(initialValue: task.dueDate ?? .now)
        _hasReminder = State(initialValue: task.reminderDate != nil)
        _reminderDate = State(initialValue: task.reminderDate ?? .now)
    }

    var body: some View
    {
        Form
        {
            Section("Task")
            {
                TextField("Title", text: $title)

                TextField("Notes", text: $notes, axis: .vertical)
                    .lineLimit(3...6)
            }

            Section("Details")
            {
                Picker("Status", selection: $status)
                {
                    ForEach(TaskStatus.allCases, id: \.self)
                    { status in
                        Text(status.displayName)
                            .tag(status)
                    }
                }

                Picker("Priority", selection: $priority)
                {
                    ForEach(TaskPriority.allCases, id: \.self)
                    { priority in
                        Text(priority.displayName)
                            .tag(priority)
                    }
                }
            }

            Section("Schedule")
            {
                Toggle("Due Date", isOn: $hasDueDate)

                if hasDueDate
                {
                    DatePicker("Due", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                }

                Toggle("Reminder", isOn: $hasReminder)

                if hasReminder
                {
                    DatePicker("Reminder", selection: $reminderDate, displayedComponents: [.date, .hourAndMinute])
                }
            }
        }
        .navigationTitle("Edit Task")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar
        {
            ToolbarItem(placement: .cancellationAction)
            {
                Button("Cancel")
                {
                    dismiss()
                }
            }

            ToolbarItem(placement: .confirmationAction)
            {
                Button("Save")
                {
                    saveChanges()
                }
                .disabled(!canSave)
            }
        }
    }

    private func saveChanges()
    {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        let now = Date()
        let previousStatus = task.status

        task.title = trimmedTitle
        task.notes = trimmedNotes.isEmpty ? nil : trimmedNotes
        task.status = status
        task.priority = priority
        task.dueDate = hasDueDate ? dueDate : nil
        task.reminderDate = hasReminder ? reminderDate : nil
        task.updatedAt = now

        if status == .completed && previousStatus != .completed
        {
            task.completedAt = now
        }
        else if status != .completed
        {
            task.completedAt = nil
        }

        do
        {
            try modelContext.save()
            dismiss()
        }
        catch
        {}
    }
}

#Preview
{
    NavigationStack
    {
        TaskEditView(task: .sample)
    }
    .sampleDataContainer()
}
