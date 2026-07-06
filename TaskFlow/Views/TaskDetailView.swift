//
//  TaskDetailView.swift
//  TaskFlow
//
//  Created by Adolfo Gerard Montilla Gonzalez on 06-07-26.
//

import SwiftData
import SwiftUI

struct TaskDetailView: View
{
    @Environment(\.modelContext) private var modelContext
    @State private var isPresentingEdit = false

    let task: TaskItem

    var body: some View
    {
        ScrollView
        {
            VStack(alignment: .leading, spacing: 20)
            {
                headerCard
                completionCard
                notesCard
                scheduleCard
                metadataCard
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Task Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar
        {
            ToolbarItem(placement: .topBarTrailing)
            {
                Button
                {
                    isPresentingEdit = true
                }
                label:
                {
                    Image(systemName: "square.and.pencil")
                }
                .accessibilityLabel("Edit Task")
            }
        }
        .sheet(isPresented: $isPresentingEdit)
        {
            NavigationStack
            {
                TaskEditView(task: task)
            }
        }
    }

    private var headerCard: some View
    {
        glassCard
        {
            VStack(alignment: .leading, spacing: 18)
            {
                VStack(alignment: .leading, spacing: 8)
                {
                    Text(task.title)
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(.primary)
                }

                HStack(spacing: 12)
                {
                    detailBadge(
                        title: "Status",
                        value: task.status.displayName,
                        systemImage: task.status.systemImage,
                        tint: task.status.tint
                    )

                    detailBadge(
                        title: "Priority",
                        value: task.priority.displayName,
                        systemImage: task.priority.systemImage,
                        tint: task.priority.tint
                    )
                }
            }
        }
    }

    private var completionCard: some View
    {
        glassCard
        {
            HStack(spacing: 14)
            {
                Image(systemName: task.status == .completed ? "checkmark.seal.fill" : "circle")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(task.status == .completed ? .green : .secondary)
                    .frame(width: 36, height: 36)

                VStack(alignment: .leading, spacing: 4)
                {
                    Text(task.status == .completed ? "Completed" : "Ready to Complete")
                        .font(.headline)

                    Text(task.status == .completed ? "This task is already marked as done." : "Tap this card when the work is finished.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture
            {
                if task.status != .completed
                {
                    completeTask()
                }
            }
            .accessibilityAddTraits(task.status == .completed ? [] : .isButton)
            .accessibilityHint(task.status == .completed ? "" : "Marks this task as completed")
        }
    }

    @ViewBuilder
    private var notesCard: some View
    {
        if let notes = task.notes, !notes.isEmpty
        {
            detailSection(title: "Notes", systemImage: "note.text")
            {
                Text(notes)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var scheduleCard: some View
    {
        detailSection(title: "Schedule", systemImage: "calendar")
        {
            VStack(spacing: 14)
            {
                detailRow(
                    title: "Due Date",
                    value: formattedDate(task.dueDate),
                    systemImage: "calendar.badge.clock"
                )

                detailRow(
                    title: "Reminder",
                    value: formattedDate(task.reminderDate),
                    systemImage: "bell"
                )

                if task.status == .completed
                {
                    detailRow(
                        title: "Completed",
                        value: formattedDate(task.completedAt),
                        systemImage: "checkmark.circle"
                    )
                }
            }
        }
    }

    private var metadataCard: some View
    {
        detailSection(title: "Activity", systemImage: "clock")
        {
            VStack(spacing: 14)
            {
                detailRow(
                    title: "Created",
                    value: formattedDate(task.createdAt),
                    systemImage: "plus.circle"
                )

                detailRow(
                    title: "Updated",
                    value: formattedDate(task.updatedAt),
                    systemImage: "arrow.triangle.2.circlepath"
                )

                detailRow(
                    title: "Source",
                    value: task.source.displayName,
                    systemImage: task.source.systemImage
                )
            }
        }
    }

    private func detailSection<Content: View>(
        title: String,
        systemImage: String,
        @ViewBuilder content: () -> Content
    ) -> some View
    {
        glassCard
        {
            VStack(alignment: .leading, spacing: 16)
            {
                Label(title, systemImage: systemImage)
                    .font(.headline)
                    .foregroundStyle(.primary)

                content()
            }
        }
    }

    private func detailBadge(
        title: String,
        value: String,
        systemImage: String,
        tint: Color
    ) -> some View
    {
        VStack(alignment: .leading, spacing: 8)
        {
            Image(systemName: systemImage)
                .font(.title3.weight(.semibold))
                .foregroundStyle(tint)

            VStack(alignment: .leading, spacing: 2)
            {
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text(value)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func detailRow(title: String, value: String, systemImage: String) -> some View
    {
        HStack(alignment: .firstTextBaseline, spacing: 12)
        {
            Image(systemName: systemImage)
                .frame(width: 24)
                .foregroundStyle(.secondary)

            Text(title)
                .foregroundStyle(.secondary)

            Spacer(minLength: 12)

            Text(value)
                .multilineTextAlignment(.trailing)
                .foregroundStyle(.primary)
        }
        .font(.subheadline)
    }

    private func completeTask()
    {
        task.markCompleted()

        do
        {
            try modelContext.save()
        }
        catch
        {}
    }

    private func formattedDate(_ date: Date?) -> String
    {
        guard let date else
        {
            return "Not set"
        }

        return date.formatted(date: .abbreviated, time: .shortened)
    }

    @ViewBuilder
    private func glassCard<Content: View>(@ViewBuilder content: () -> Content) -> some View
    {
        let card = content()
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)

        if #available(iOS 26.0, *)
        {
            card
                .glassEffect(.regular, in: .rect(cornerRadius: 22))
        }
        else
        {
            card
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }
}

#Preview
{
    NavigationStack
    {
        TaskDetailView(task: .sample)
    }
    .sampleDataContainer()
}
