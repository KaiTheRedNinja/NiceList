//
//  FlatCheckListView.swift
//  NiceList
//
//  Created by Kai Quan Tay on 27/12/26.
//

import SwiftUI

struct FlatCheckListView: View {
    @Binding var checkList: FlatCheckList
    var filloutId: FillableFlatCheckList.ID?

    var body: some View {
        List {
            Section {
                if let filloutId {
                    Text(filloutId.uuidString)
                }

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

struct FlatCheckListFilloutSelector: View {
    @Binding var selectedChecklistFillID: FillableFlatCheckList.ID?
    var manager: FlatCheckListManager
    var container: FlatCheckListContainer

    var body: some View {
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
                selectedChecklistFillID = manager.createBlankFillout(forCheckListId: container.id)
            } label: {
                Image(systemName: "plus")
                    .frame(minWidth: 30, maxWidth: .infinity)
                    .frame(height: 30)
            }
            .padding(10)
        }
    }
}
