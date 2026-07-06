//
//  DataContainer.swift
//  TaskFlow
//
//  Created by Adolfo Gerard Montilla Gonzalez on 06-07-26.
//

import SwiftData
import SwiftUI

@Observable
@MainActor
class DataContainer
{
    let modelContainer: ModelContainer

    var context: ModelContext
    {
        modelContainer.mainContext
    }

    init(includeSampleTasks: Bool = false)
    {
        let schema = Schema([
            TaskItem.self,
        ])

        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: includeSampleTasks)

        do
        {
            modelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])

            if includeSampleTasks
            {
                loadSampleTasks()
            }

            try context.save()
        }
        catch
        {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }

    private func loadSampleTasks()
    {
        for task in TaskItem.sampleData
        {
            context.insert(task)
        }
    }
}

private let sampleContainer = DataContainer(includeSampleTasks: true)

extension View
{
    func sampleDataContainer() -> some View
    {
        self
            .environment(sampleContainer)
            .modelContainer(sampleContainer.modelContainer)
    }
}
