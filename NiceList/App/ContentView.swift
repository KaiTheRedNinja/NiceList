import SwiftUI
import Playgrounds

struct ContentView: View {
    var body: some View {
        Text("ARGHHHH")
    }
}

/*
struct ContentView: View {
    @State var manager: CheckListManager = .init()

    @State var selectedChecklistID: MainPage?

    var body: some View {
        NavigationSplitView {
            List {
                Section {
                    ForEach(manager.containers) { container in
                        Button {
                            selectedChecklistID = .create(id: container.id)
                        } label: {
                            HStack {
                                Text(container.template.name)
                                Spacer()
                                Text("\(container.filledInstances.count)")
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
                    selectedChecklistID = .create(id: manager.createEmptyChecklist())
                } label: {
                    Image(systemName: "plus")
                        .frame(minWidth: 30, maxWidth: .infinity)
                        .frame(height: 30)
                }
                .padding(10)
            }
        } detail: {
            switch selectedChecklistID {
            case .create(let id):
                if let index = manager.containers.firstIndex(\.id, eq: id) {
                    CheckListCreateView(checkList: $manager.containers[index].template)
                } else {
                    Text("Could not find checklist")
                }
            case .fill:
//                if let index = manager.containers.firstIndex(\.id, eq: id) {
//                    CheckListFillView(checkList: $manager.containers[index].template)
//                } else {
//                    Text("Could not find checklist")
//                }
                Text("NOT IMPLEMENTED YET")
            case nil:
                Text("Select a checklist")
            }
        }
        .onAppear {
            manager.load()
            if let first = manager.containers.first { selectedChecklistID = .create(id: first.id) }
        }
        .onDisappear {
            // TODO: save every few sec/mins too
            manager.save()
        }
    }

    enum MainPage {
        case create(id: CheckList.CheckListID)
        case fill(id: CheckList.CheckListID)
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
*/
