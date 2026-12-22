//
//  CheckList.swift
//  NiceList
//
//  Created by Kai Quan Tay on 21/12/26.
//

import Foundation

struct CheckList: Identifiable, Codable, Hashable {
    var name: String
    var id: CheckListID = .init()
    var items: [CheckItem]

    struct CheckListID: Hashable, Codable {
        private var id: UUID = .init()
        init() {}
        init(from decoder: any Decoder) throws { id = try UUID(from: decoder) }
        func encode(to encoder: any Encoder) throws { try id.encode(to: encoder) }
    }

    static func empty() -> CheckList { CheckList(name: "Untitled Checklist", items: ["Untitled Item"]) }

    static let example = CheckList(name: "Example", items: [
        .init(title: "Regulator", childItems: [
            "Tank mouth was dried",
            "Regulator attached onto tank",
            "Primary and secondary air supply are on right hand side of BCD",
            "Secondary air supply cable tucked into pocket of BCD",
            "Gas pressure gauge tucked into waist strap of BCD",
            "One cable securely plugged into BCD inflation valve",
            "Tank pressure is around 200",
            .init(title: "Breathe test", childItems: [
                "When gas tank opened, you do NOT hear any hissing sounds",
                "The gas does not smell or taste like anything",
                "When breathing, the dial on the gas pressure gauge does NOT move"
            ]),
        ]),
        .init(title: "Buoyancy Control Device (BCD)", childItems: [
            "Safety loop attached to tank UNDER the regulator",
            "Tank strap attached 6-8cm under the label of the tank",
            "Side, waist, and chest straps all work"
        ]),
    ])
}

class CheckListContainer: Identifiable, Codable {
    var id: CheckList.ID { template.id }
    var template: CheckList
    var filledInstances: [FilledCheckList]

    init(template: CheckList, filledInstances: [FilledCheckList] = []) {
        self.template = template
        self.filledInstances = filledInstances
    }

    func createFillable() -> FillableCheckList { .init(fillDate: .now, template: template) }
}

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
                reindex(items: &itemCopy.childItems)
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
        while cursor < queue.count { queue.append(contentsOf: queue[cursor].childItems); cursor += 1 }

        return .init(fillDate: .now, checks: queue.map { $0.completed })
    }
}

struct FilledCheckList: Codable {
    var fillDate: Date
    var checks: [Bool]
}

struct CheckItem: Identifiable, Codable, ExpressibleByStringLiteral, Hashable {
    typealias StringLiteralType = String

    var id: CheckItemID = .init()

    /// If this check item is completed or not
    var completed: Bool
    /// The title of the checlist item
    var title: String
    /// The child checklist items under this one
    var childItems: [CheckItem]

    struct CheckItemID: Hashable, Codable {
        private var id: UUID = .init()
        init() {}
        init(from decoder: any Decoder) throws { id = try UUID(from: decoder) }
        func encode(to encoder: any Encoder) throws { try id.encode(to: encoder) }
    }

    init(completed: Bool = false, title: String, childItems: [CheckItem] = []) {
        self.completed = false
        self.title = title
        self.childItems = childItems
    }

    init(stringLiteral value: String) {
        self.completed = false
        self.title = value
        self.childItems = []
    }
}
