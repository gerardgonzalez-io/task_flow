//
//  TaskEntryView.swift
//  TaskFlow
//
//  Created by Adolfo Gerard Montilla Gonzalez on 06-07-26.
//

import SwiftData
import SwiftUI

struct TaskEntryView: View
{
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var title = ""
    @State private var notes = ""
    @State private var status: TaskStatus
    @State private var priority = TaskPriority.normal
    @State private var hasDueDate = false
    @State private var dueDate = Date()
    @State private var hasReminder = false
    @State private var reminderDate = Date()

    private var canSave: Bool
    {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    init(initialStatus: TaskStatus = .pending)
    {
        _status = State(initialValue: initialStatus)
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
        .navigationTitle("New Task")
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
                    saveTask()
                }
                .disabled(!canSave)
            }
        }
    }

    private func saveTask()
    {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        let now = Date()

        let task = TaskItem(
            title: trimmedTitle,
            notes: trimmedNotes.isEmpty ? nil : trimmedNotes,
            status: status,
            priority: priority,
            dueDate: hasDueDate ? dueDate : nil,
            reminderDate: hasReminder ? reminderDate : nil,
            createdAt: now,
            updatedAt: now,
            completedAt: status == .completed ? now : nil,
            source: .manual
        )

        modelContext.insert(task)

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
        TaskEntryView()
    }
    .sampleDataContainer()
}
