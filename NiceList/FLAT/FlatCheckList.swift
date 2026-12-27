//
//  FlatCheckList.swift
//  NiceList
//
//  Created by Kai Quan Tay on 26/12/26.
//

import Foundation

struct FlatCheckList: Hashable, Identifiable, Codable {
    var id: UUID = .init()

    var name: String
    var items: [FlatCheckListItem]

    var completedItems: Int { items.count { $0.isComplete } }

    func asMarkdownString() -> String {
        """
        Checklist ID: \(id)
        Checklist Name: \(name)
        \(items.map { " -[\($0.isComplete ? "x": " ")] \($0.title)" }.joined(separator: "\n"))
        """
    }
}

struct FlatCheckListItem: Hashable, Identifiable, Codable, ExpressibleByStringLiteral {
    var id: UUID = .init()

    var isComplete: Bool
    var title: String

    init(id: UUID = .init(), isComplete: Bool = false, title: String) {
        self.id = id
        self.isComplete = isComplete
        self.title = title
    }

    init(stringLiteral value: String) {
        self.title = value
        self.isComplete = false
    }
}

struct FlatCheckListContainer: Hashable, Identifiable, Codable {
    var id: UUID { template.id }

    var template: FlatCheckList
    var fillouts: [FillableFlatCheckList] = []
}

struct FillableFlatCheckList: Hashable, Identifiable, Codable {
    var fillDate: Date
    var instanceId: UUID = .init()
    var id: UUID { instanceId}

    var template: FlatCheckList // for reference

    func asMarkdownString() -> String {
        """
        Filled date: \(fillDate.formatted())
        Instance ID: \(instanceId)
        \(template.asMarkdownString())
        """
    }
}

extension Date {
    func formatted(dateStyle: DateFormatter.Style = .long, timeStyle: DateFormatter.Style = .medium) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = dateStyle
        formatter.timeStyle = timeStyle

        return formatter.string(from: self)
    }
}
