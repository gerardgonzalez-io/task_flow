//
//  TaskSource.swift
//  TaskFlow
//
//  Created by Adolfo Gerard Montilla Gonzalez on 06-07-26.
//

import Foundation

enum TaskSource: String, CaseIterable, Codable, Hashable
{
    case manual
    case voice
    case shortcut

    var displayName: String
    {
        switch self
        {
        case .manual:
            "Manual Entry"
        case .voice:
            "Voice Capture"
        case .shortcut:
            "Shortcut"
        }
    }

    var systemImage: String
    {
        switch self
        {
        case .manual:
            "keyboard"
        case .voice:
            "waveform"
        case .shortcut:
            "sparkles"
        }
    }
}
