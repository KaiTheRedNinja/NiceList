//
//  CheckList.swift
//  NiceList
//
//  Created by Kai Quan Tay on 21/12/26.
//

import Foundation

struct CheckList: Identifiable, Codable {
    var name: String
    var id: CheckListID = .init()
    var items: [CheckItem]

    struct CheckListID: Hashable, Codable {
        private var id: UUID = .init()
        init() {}
        init(from decoder: any Decoder) throws { id = try UUID(from: decoder) }
        func encode(to encoder: any Encoder) throws { try id.encode(to: encoder) }
    }

    /// Recalculates the `index` property for each item in `items`. Note that this makes like a bajillion copies.
    ///
    mutating func reindexCheckList() {
        var currIndex = 0
        func reindex(items: inout [CheckItem]) {
            for (index, item) in items.enumerated() {
                var itemCopy = item
                itemCopy.index = currIndex
                currIndex += 1
                reindex(items: &itemCopy.childItems)
                items[index] = itemCopy
            }
        }
        reindex(items: &items)
    }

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

struct CheckListContainer: Codable {
    var id: CheckList.ID { checkList.id }
    var checkList: CheckList
    var filledInstances: [FilledCheckList] = []

    func createFilledInstance() -> FilledCheckList {
        guard !checkList.items.isEmpty else { return .init(fillDate: .now, checks: []) }
        var queue: [CheckItem] = checkList.items
        var cursor: Int = 0
        while cursor < queue.count { queue.append(contentsOf: queue[cursor].childItems); cursor += 1 }
        let totalItemCount = cursor

        return .init(fillDate: .now, checks: .init(repeating: false, count: totalItemCount))
    }
}

struct FilledCheckList: Codable {
    var fillDate: Date
    var checks: [Bool]
}

struct CheckItem: Codable, ExpressibleByStringLiteral {
    typealias StringLiteralType = String

    /// The title of the checlist item
    var title: String
    /// The index of the checklist item in the checklist (not in the group that it's in)
    var index: Int = -1
    /// The child checklist items under this one
    var childItems: [CheckItem] = []

    init(title: String, childItems: [CheckItem] = []) {
        self.title = title
        self.childItems = childItems
    }

    init(stringLiteral value: String) {
        self.title = value
    }
}
