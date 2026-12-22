//
//  CheckListCreateView.swift
//  NiceList
//
//  Created by Kai Quan Tay on 21/12/26.
//

import SwiftUI

struct CheckListCreateView: View {
    @Binding var checkList: CheckList

    var body: some View {
        List {
            Section {
                ForEach($checkList.items) { $item in
                    CheckListItemView(item: $item, depth: 0)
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
            }

            ToolbarItem(placement: .primaryAction) {
                Button {
                    checkList.items.append(.init(title: "Untitled Item"))
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
    }
}

struct CheckListItemView: View {
    @State var expanded: Bool = false
    @State var hovering: Bool = false
    @Binding var item: CheckItem
    var depth: Int

    var body: some View {
        HStack(spacing: 0) {
            Image(systemName: "\(depth).circle")
            Spacer().frame(width: 10)
            ForEach(0..<depth, id: \.self) { _ in
                Divider().padding(.vertical, -6)
                Spacer().frame(width: 10)
            }
            TextField("Checklist Item", text: $item.title)
            Spacer()

            Image(systemName: "plus")
                .foregroundStyle(Color.accentColor)
                .onTapGesture { newChildElement() }
                .opacity(hovering ? 1 : 0)
            Spacer().frame(width: 10)
            Image(systemName: "chevron.right")
                .rotationEffect(.degrees(expanded ? 90 : 0))
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        expanded.toggle()
                    }
                }
        }
        .listRowSeparator(.hidden)
        .onHover(perform: { hovering = $0 })
        .onAppear { expanded = !item.childItems.isEmpty }

        if expanded {
            ForEach($item.childItems) { $child in
                CheckListItemView(item: $child, depth: depth + 1)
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
