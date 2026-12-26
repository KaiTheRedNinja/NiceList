import SwiftUI
import Playgrounds

let doneWidth: CGFloat = 50

struct ContentView: View {
    @State var manager: FlatCheckListManager = .init()

    @State var selectedChecklistID: FlatCheckList.ID?

    @State var saveTask: Task<Void, Never>?

    var body: some View {
        NavigationSplitView {
            List {
                Section {
                    ForEach(manager.containers) { container in
                        Button {
                            selectedChecklistID = container.id
                        } label: {
                            HStack {
                                Text(container.template.name)
                                Spacer()
                                Text("\(container.fillouts.count)")
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .buttonStyle(.plain)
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
        } detail: {
            if let selectedChecklistID {
                if let index = manager.containers.firstIndex(\.id, eq: selectedChecklistID) {
                    FlatCheckListView(checkList: $manager.containers[index].template)
                } else {
                    Text("Could not find checklist")
                }
            } else {
                Text("Select a checklist")
            }
        }
        .onAppear {
            manager.load()
            if let first = manager.containers.first { selectedChecklistID = first.id }
        }
        .onDisappear {
            // save every few sec/mins
            manager.save()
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

struct FlatCheckListView: View {
    @Binding var checkList: FlatCheckList

    var body: some View {
        List {
            Section {
                // header
                HStack(spacing: 5) {
                    Text("Done?")
                        .frame(width: doneWidth, alignment: .center)
                    Divider()
                    Text("Checklist Item")

                    Spacer()
                }
                .bold()

                ForEach($checkList.items) { $item in
                    FlatCheckListItemView(
                        item: $item,
                        delete: { checkList.items.removeAll(where: { $0.id == item.id }) },
                        newItemUnder: {
                            guard let index = checkList.items.firstIndex(of: item) else { return }
                            checkList.items.insert("New Item", at: index+1)
                        }
                    )
                }
            }
        }
        .listStyle(.inset)
        .alternatingRowBackgrounds()
        .toolbar(removing: .title)
        .toolbar {
            ToolbarItem(placement: .navigation) {
                TextField("Checklist Name", text: $checkList.name)
                    .font(.title3)
                    .padding(.horizontal, 5)
            }
        }
        .overlay(alignment: .bottom) {
            HStack {
                Spacer()

                Button {
                    checkList.items.append(.init(title: "Untitled Item"))
                } label: {
                    Image(systemName: "plus")
                }
            }
            .padding(5)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                Rectangle().fill(.regularMaterial)
            }
        }
    }
}

struct FlatCheckListItemView: View {
    @State var hovering: Bool = false
    @Binding var item: FlatCheckListItem
    var delete: () -> Void
    var newItemUnder: () -> Void

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: "app.fill")
                .foregroundStyle(.secondary)
                .frame(width: doneWidth, alignment: .center)
            Divider()
            TextField("Checklist Item", text: $item.title)
                .textFieldStyle(.roundedBorder)
            Spacer()

            Image(systemName: "plus")
                .foregroundStyle(Color.accentColor)
                .opacity(hovering ? 1 : 0)
                .onTapGesture { newItemUnder() }
        }
        .listRowSeparator(.hidden)
        .onHover(perform: { hovering = $0 })
        .contextMenu {
            Button("Delete") {
                delete()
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
