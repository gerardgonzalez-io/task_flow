//
//  TaskFlowApp.swift
//  TaskFlow
//
//  Created by Adolfo Gerard Montilla Gonzalez on 06-07-26.
//

import SwiftData
import SwiftUI

@main
struct TaskFlowApp: App
{
    let dataContainer = DataContainer()

    var body: some Scene
    {
        WindowGroup
        {
            TaskListView()
                .environment(dataContainer)
        }
        .modelContainer(dataContainer.modelContainer)
    }
}
