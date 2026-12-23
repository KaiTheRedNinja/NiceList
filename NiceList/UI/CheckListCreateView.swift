//
//  CheckListCreateView.swift
//  NiceList
//
//  Created by Kai Quan Tay on 21/12/26.
//

import SwiftUI

struct CheckListCreateView: View {
    @Binding var checkList: CheckList

    @State var editing: Bool = false

    var body: some View {
        Table(of: Binding<CheckItem>.self) {
            TableColumn("Name") { $item in
                TextField("Checklist Item", text: $item.title)
                    .textFieldStyle(.roundedBorder)
            }
        } rows: {
            ForEach($checkList.items) { $topLevelItem in
                OutlineGroup($topLevelItem, children: \.childItems) { $item in
                    TableRow($item)
                }
            }
        }

        List {
            Section {
                ForEach($checkList.items) { $item in
                    CheckListItemView(
                        item: $item,
                        delete: { checkList.items.removeAll(where: { $0.id == item.id }) },
                        depth: 0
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

            ToolbarItem(placement: .primaryAction) {
                Button {
                    // start a checklist
                } label: {
                    Image(systemName: "checklist")
                }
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

struct CheckListItemView: View {
    @State var expanded: Bool = false
    @State var hovering: Bool = false
    @Binding var item: CheckItem
    var delete: () -> Void
    var depth: Int

    var body: some View {
        HStack(spacing: 0) {
            Image(systemName: "app.fill")
                .foregroundStyle(.secondary)
            Spacer().frame(width: 10)
            ForEach(0..<depth, id: \.self) { _ in
                Divider().padding(.vertical, -6)
                Spacer().frame(width: 10)
            }
            TextField("Checklist Item", text: $item.title)
                .textFieldStyle(.roundedBorder)
            Spacer()

            Image(systemName: "plus")
                .foregroundStyle(Color.accentColor)
                .opacity(hovering ? 1 : 0)
                .overlay {
                    if !hovering && item.childItems.count > 0 {
                        Text("\(item.childItems.count)")
                            .minimumScaleFactor(0.5)
                    }
                }
                .onTapGesture { newChildElement() }
            Spacer().frame(width: 10)
            Image(systemName: "chevron.right")
                .rotationEffect(.degrees(expanded ? 90 : 0))
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        expanded.toggle()
                    }
                }
                .opacity(item.childItems.isEmpty ? 0 : 1)
        }
        .listRowSeparator(.hidden)
        .onHover(perform: { hovering = $0 })
        .contextMenu {
            Button("Delete") {
                delete()
            }
        }
        .onAppear { expanded = !item.childItems.isEmpty }

        if expanded {
            ForEach($item.childItems) { $child in
                CheckListItemView(
                    item: $child,
                    delete: { item.childItems.removeAll(where: { $0.id == child.id }) },
                    depth: depth + 1
                )
            }
        }
    }

    func newChildElement() {
        item.childItems.append(.init(title: "Untitled Child"))
        withAnimation(.easeInOut(duration: 0.2)) {
            expanded = true
        }
    }
}
