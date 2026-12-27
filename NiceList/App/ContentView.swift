import SwiftUI
import Playgrounds

let doneWidth: CGFloat = 50

struct ContentView: View {
    @State var manager: FlatCheckListManager = .init()

    @State var selectedChecklistID: FlatCheckList.ID?
    @State var selectedChecklistFillIDs: [FlatCheckList.ID: FillableFlatCheckList.ID] = [:]

    @State var saveTask: Task<Void, Never>?

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedChecklistID) {
                Section {
                    ForEach(manager.containers.reversed()) { container in
                        HStack {
                            Text(container.template.name)
                            Spacer()
                            Text("\(container.fillouts.count)")
                                .foregroundStyle(.secondary)
                        }
                        .contextMenu {
                            Button("Copy as Markdown") {
                                NSPasteboard.general.clearContents()
                                NSPasteboard.general.setString(container.template.asMarkdownString(), forType: .string)
                            }
                        }
                        .tag(container.id)
                    }

                    if manager.containers.isEmpty {
                        Text("No Lists")
                    }
                }
            }
            .overlay(alignment: .bottom) {
                Button {
                    selectedChecklistID = manager.createEmptyChecklist()
                } label: {
                    Text("New Checklist")
                        .frame(minWidth: 30, maxWidth: .infinity)
                        .frame(height: 30)
                }
                .padding(10)
            }
        } content: {
            if let selectedChecklistID {
                if let containerIndex = manager.containers.firstIndex(\.id, eq: selectedChecklistID) {
                    // if we have a selected container, use it
                    if let selectedChecklistFillID = selectedChecklistFillIDs[selectedChecklistID],
                       let filloutIndex = manager.containers[containerIndex].fillouts.firstIndex(\.id, eq: selectedChecklistFillID) {
                        FlatCheckListView(
                            checkList: $manager.containers[containerIndex].fillouts[filloutIndex].template,
                            editMode: .fillable,
                            copyChecklist: {
                                self.selectedChecklistID = manager.copyChecklist(manager.containers[containerIndex].template)
                            },
                            resetChecklist: { manager.resetChecklist(id: selectedChecklistID) }
                        )
                        .id(selectedChecklistFillID)
                    } else {
                        FlatCheckListView(
                            checkList: $manager.containers[containerIndex].template,
                            editMode: manager.containers[containerIndex].fillouts.isEmpty ? .editible : .locked,
                            copyChecklist: {
                                self.selectedChecklistID = manager.copyChecklist(manager.containers[containerIndex].template)
                            },
                            resetChecklist: { manager.resetChecklist(id: selectedChecklistID) }
                        )
                        .id(selectedChecklistID)
                    }
                } else {
                    Text("Could not find checklist")
                }
            } else {
                Text("Please select a checklist")
            }
        } detail: {
            Group {
                if let selectedChecklistID {
                    if let container = manager.containers.first(\.id, eq: selectedChecklistID) {
                        FlatCheckListFilloutSelector(
                            selectedChecklistFillID: $selectedChecklistFillIDs[selectedChecklistID],
                            manager: manager,
                            container: container
                        )
                    } else {
                        Text("Could not find checklist")
                    }
                } else {
                    Text("Please select a checklist")
                }
            }
            .navigationSplitViewColumnWidth(min: 150, ideal: 200, max: 250)
        }
        .onAppear {
            manager.load()
            if let last = manager.containers.last { selectedChecklistID = last.id }
        }
        .onDisappear {
            // save every few sec/mins
            manager.save()
        }
        .onChange(of: selectedChecklistID) { oldValue, newValue in
            guard let newValue, oldValue != newValue, selectedChecklistFillIDs[newValue] == nil else { return }
            // select the first fillout for the current checklist
            guard let checklist = manager.containers.first(\.id, eq: newValue), let last = checklist.fillouts.last else { return }
            selectedChecklistFillIDs[newValue] = last.id
        }
        .onChange(of: manager.containers) { _, _ in
            saveTask?.cancel()
            saveTask = Task {
                do {
                    try await Task.sleep(for: .seconds(2))
                    try Task.checkCancellation()
                    manager.save()
                    print("Autosaved!")
                } catch {
                    // swallow error, is expected
                    return
                }
            }
        }
    }
}

extension ForEach {
    public init<Aux: RandomAccessCollection>(
        indicesOf data: Aux,
        @ContentBuilder content: @escaping (Data.Element) -> Content
    ) where Data == Aux.Indices, ID == Data.Element {
        self.init(data.indices, id: \.self, content: content)
    }
}

extension Collection {
    @inlinable public func first<V: Equatable>(_ keyPath: KeyPath<Element, V>, eq value: V) -> Element? {
        self.first(where: { $0[keyPath: keyPath] == value })
    }
    @inlinable public func firstIndex<V: Equatable>(_ keyPath: KeyPath<Element, V>, eq value: V) -> Index? {
        self.firstIndex(where: { $0[keyPath: keyPath] == value })
    }
}
