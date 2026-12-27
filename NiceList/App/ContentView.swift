import SwiftUI
import Playgrounds

let doneWidth: CGFloat = 50

struct ContentView: View {
    @State var manager: FlatCheckListManager = .init()

    @State var selectedChecklistID: FlatCheckList.ID?
    @State var selectedChecklistFillID: FillableFlatCheckList.ID?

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
                    Image(systemName: "plus")
                        .frame(minWidth: 30, maxWidth: .infinity)
                        .frame(height: 30)
                }
                .padding(10)
            }
        } content: {
            if let selectedChecklistID {
                if let index = manager.containers.firstIndex(\.id, eq: selectedChecklistID) {
                    FlatCheckListView(
                        checkList: $manager.containers[index].template,
                        filloutId: selectedChecklistFillID
                    )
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
                        List(selection: $selectedChecklistFillID) {
                            // list of the available items
                            ForEach(container.fillouts.reversed()) { fillout in
                                HStack {
                                    Text(fillout.fillDate.formatted())
                                    Spacer()
                                    Text("\(fillout.template.completedItems)")
                                }
                                .tag(fillout.instanceId)
                            }
                        }
                        .overlay(alignment: .bottom) {
                            Button {
                                selectedChecklistFillID = manager.createBlankFillout(forCheckListId: selectedChecklistID)
                            } label: {
                                Image(systemName: "plus")
                                    .frame(minWidth: 30, maxWidth: .infinity)
                                    .frame(height: 30)
                            }
                            .padding(10)
                        }
                    } else {
                        Text("Could not find checklist")
                    }
                } else {
                    Text("Please select a checklist")
                }
            }
            .frame(maxWidth: 250)
        }
        .onAppear {
            manager.load()
            if let first = manager.containers.first { selectedChecklistID = first.id }
        }
        .onDisappear {
            // save every few sec/mins
            manager.save()
        }
        .onChange(of: selectedChecklistID) { oldValue, newValue in
            if newValue == nil {
                selectedChecklistFillID = nil
            } else if newValue != oldValue {
                // consider selecting the first fill instead?
                selectedChecklistFillID = nil
            }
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
