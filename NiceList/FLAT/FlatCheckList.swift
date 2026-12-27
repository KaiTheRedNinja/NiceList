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
}
