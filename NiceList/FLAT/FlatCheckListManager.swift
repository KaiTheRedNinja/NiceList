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

            self.containers = [
                .init(template: .init(name: "Diving Checklist", items: [
                    "Tank mouth was dried",
                    "Regulator attached onto tank",
                    "Primary and secondary air supply are on right hand side of BCD",
                    "Secondary air supply cable tucked into pocket of BCD",
                    "Gas pressure gauge tucked into waist strap of BCD",
                    "One cable securely plugged into BCD inflation valve",
                    "Tank pressure is around 200",
                    "When gas tank opened, you do NOT hear any hissing sounds",
                    "The gas does not smell or taste like anything",
                    "When breathing, the dial on the gas pressure gauge does NOT move",
                    "Safety loop attached to tank UNDER the regulator",
                    "Tank strap attached 6-8cm under the label of the tank",
                    "Side, waist, and chest straps all work"
                ]))
            ]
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
