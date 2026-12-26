//
//  CheckListManager.swift
//  NiceList
//
//  Created by Kai Quan Tay on 21/12/26.
//

import SwiftUI

/*

@Observable
class CheckListManager {
    var containers: [CheckListContainer] = []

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

    func createEmptyChecklist() -> CheckList.CheckListID {
        let empty = CheckList.empty()
        let container = CheckListContainer(template: empty)
        containers.append(container)
        return empty.id
    }
}
*/

enum FileSystem {
    static func read<T: Decodable>(_: T.Type = T.self, from path: String) throws -> T {
        let url = docsDir().appending(path: path)
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        let info = try decoder.decode(T.self, from: data)
        return info
    }

    static func write<T: Encodable>(_ value: T, to path: String) throws {
        let encoder = JSONEncoder()
        let data = try encoder.encode(value)
        let url = docsDir().appending(path: path)

        // create parent dir if it doesn't exist
        let parent = url.deletingLastPathComponent()
        var isDir: ObjCBool = false
        if !FileManager.default.fileExists(atPath: parent.path(), isDirectory: &isDir) || !isDir.boolValue {
            try FileManager.default.createDirectory(at: parent, withIntermediateDirectories: true)
        }

        // write the data
        try data.write(to: url)
    }

    static func docsDir() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
}
