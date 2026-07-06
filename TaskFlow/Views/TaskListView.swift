//
//  ContentView.swift
//  TaskFlow
//
//  Created by Adolfo Gerard Montilla Gonzalez on 06-07-26.
//

import SwiftData
import SwiftUI

struct TaskListView: View
{
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TaskItem.createdAt, order: .reverse) private var tasks: [TaskItem]
    @State private var selectedStatus = TaskStatus.pending
    @State private var isPresentingEntry = false

    private let filterStatuses: [TaskStatus] = [.pending, .inProgress, .completed]

    private var filteredTasks: [TaskItem]
    {
        tasks.filter
        {
            $0.status == selectedStatus
        }
    }

    @ViewBuilder
    private var content: some View
    {
        VStack(spacing: 0)
        {
            Picker("Task Status", selection: $selectedStatus)
            {
                ForEach(filterStatuses, id: \.self)
                { status in
                    Text(status.displayName)
                        .tag(status)
                }
            }
            .pickerStyle(.segmented)
            .padding()

            if filteredTasks.isEmpty
            {
                ContentUnavailableView(
                    "No \(selectedStatus.displayName) Tasks",
                    systemImage: "checklist",
                    description: Text("Tap + to create a new task.")
                )
            }
            else
            {
                List
                {
                    ForEach(filteredTasks)
                    { task in
                        NavigationLink
                        {
                            TaskDetailView(task: task)
                        }
                        label:
                        {
                            taskRow(task)
                        }
                        .swipeActions(edge: .leading, allowsFullSwipe: true)
                        {
                            if task.status != .completed
                            {
                                Button
                                {
                                    completeTask(task)
                                }
                                label:
                                {
                                    Label("Complete", systemImage: "checkmark.circle")
                                }
                                .tint(.green)
                            }
                        }
                        .swipeActions
                        {
                            Button(role: .destructive)
                            {
                                deleteTask(task)
                            }
                            label:
                            {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
    }

    var body: some View
    {
        NavigationStack
        {
            content
                .navigationTitle("Tasks")
                .toolbar
                {
                    ToolbarItem(placement: .topBarTrailing)
                    {
                        Button
                        {
                            isPresentingEntry = true
                        }
                        label:
                        {
                            Image(systemName: "plus")
                        }
                        .accessibilityLabel("Add Task")
                    }
                }
                .sheet(isPresented: $isPresentingEntry)
                {
                    NavigationStack
                    {
                        TaskEntryView(initialStatus: selectedStatus)
                    }
                }
        }
    }

    private func taskRow(_ task: TaskItem) -> some View
    {
        VStack(alignment: .leading, spacing: 6)
        {
            HStack(alignment: .firstTextBaseline)
            {
                Text(task.title)
                    .font(.headline)

                Spacer()

                Text(task.priority.rawValue.capitalized)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if let notes = task.notes, !notes.isEmpty
            {
                Text(notes)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Text(task.status.displayName)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }

    private func completeTask(_ task: TaskItem)
    {
        task.markCompleted()

        do
        {
            try modelContext.save()
        }
        catch
        {}
    }

    private func deleteTask(_ task: TaskItem)
    {
        modelContext.delete(task)

        do
        {
            try modelContext.save()
        }
        catch
        {}
    }
}

#Preview
{
    NavigationStack
    {
        TaskListView()
            .sampleDataContainer()
    }
}
