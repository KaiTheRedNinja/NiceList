//
//  FillableCheckList.swift
//  NiceList
//
//  Created by Kai Quan Tay on 23/12/26.
//

import SwiftUI

struct FillableCheckList: Hashable {
    var fillDate: Date
    var template: CheckList // for reference

    init(fillDate: Date, template: CheckList) {
        self.fillDate = fillDate
        self.template = template
    }

    init?(template: CheckList, filled: FilledCheckList) {
        self.fillDate = filled.fillDate
        self.template = template

        var currIndex = 0
        func reindex(items: inout [CheckItem]) {
            for (index, item) in items.enumerated() where currIndex < filled.checks.count {
                var itemCopy = item
                itemCopy.completed = filled.checks[currIndex]
                currIndex += 1
                if var childItems = itemCopy.childItems {
                    reindex(items: &childItems)
                    itemCopy.childItems = childItems
                }
                items[index] = itemCopy
            }
        }
        reindex(items: &self.template.items)

        if currIndex >= filled.checks.count { return nil }
    }

    func createFilledInstance() -> FilledCheckList {
        guard !template.items.isEmpty else { return .init(fillDate: .now, checks: []) }
        var queue: [CheckItem] = template.items
        var cursor: Int = 0
        while cursor < queue.count { queue.append(contentsOf: queue[cursor].childItems ?? []); cursor += 1 }

        return .init(fillDate: .now, checks: queue.map { $0.completed })
    }
}

struct FilledCheckList: Codable {
    var fillDate: Date
    var checks: [Bool]
}
