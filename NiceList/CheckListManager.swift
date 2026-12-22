//
//  CheckListManager.swift
//  NiceList
//
//  Created by Kai Quan Tay on 21/12/26.
//

import SwiftUI

@Observable
class CheckListManager {
    var containers: [CheckListContainer] = []

    func createEmptyChecklist() -> CheckList.CheckListID {
        let empty = CheckList.empty()
        let container = CheckListContainer(template: empty)
        containers.append(container)
        return empty.id
    }
}
