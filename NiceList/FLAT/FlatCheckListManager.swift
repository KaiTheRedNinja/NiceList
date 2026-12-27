//
//  FlatCheckListManager.swift
//  NiceList
//
//  Created by Kai Quan Tay on 26/12/26.
//

import SwiftUI

@Observable
class FlatCheckListManager {
    var containers: [FlatCheckListContainer] = []

    init(containers: [FlatCheckListContainer] = []) {
        self.containers = containers
    }

    func load() {
        do {
            self.containers = try FileSystem.read(from: "containers.json")
        } catch {
            print("Could not load container: \(error)")
        }
    }

    func save() {
        do {
            try FileSystem.write(containers, to: "containers.json")
        } catch {
            print("Could not save container: \(error)")
        }
    }

    func createEmptyChecklist() -> FlatCheckList.ID {
        let empty = FlatCheckList(
            name: "Untitled Checklist \(containers.count + 1)",
            items: [.init(stringLiteral: "Checklist \(containers.count + 1) - First Item")]
        )
        let container = FlatCheckListContainer(template: empty)
        containers.append(container)
        return empty.id
    }

    func copyChecklist(_ checklist: FlatCheckList) -> FlatCheckList.ID {
        var copy = checklist
        copy.id = .init()
        copy.name = "Copy of " + copy.name
        let container = FlatCheckListContainer(template: copy)
        containers.append(container)
        return copy.id
    }

    func resetChecklist(id checkListId: FlatCheckList.ID) {
        guard let index = containers.firstIndex(\.id, eq: checkListId) else { return }
        containers[index].fillouts = []
    }

    func createBlankFillout(forCheckListId checkListId: FlatCheckList.ID) -> FillableFlatCheckList.ID? {
        guard let index = containers.firstIndex(\.id, eq: checkListId) else { return nil }

        let blank = FillableFlatCheckList(fillDate: .now, template: containers[index].template)
        containers[index].fillouts.append(blank)
        return blank.id
    }
}
