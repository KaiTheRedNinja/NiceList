//
//  CheckListCreateView.swift
//  NiceList
//
//  Created by Kai Quan Tay on 21/12/26.
//

import SwiftUI

struct CheckListCreateView: View {
    @State var checkList: CheckList = .empty()

    var body: some View {
        List {
            Section {
                HStack {
                    Text("Checklist Name:")
                    TextField("", text: $checkList.name)
                        .textFieldStyle(.plain)
                        .multilineTextAlignment(.trailing)
                }
            }

            Section {
                ForEach(indicesOf: checkList.items) { index in
                    CheckListItemView(item: $checkList.items[index])
                }
            } footer: {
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
    @Binding var item: CheckItem

    var body: some View {
        Group {
            if item.childItems.isEmpty {
                HStack {
                    itemLabel
                    Image(systemName: "plus")
                        .foregroundStyle(Color.accentColor)
                        .onTapGesture {
                            newChildElement()
                        }
                }
            } else {
                DisclosureGroup(isExpanded: $expanded) {
                    itemLabel
                } label: {
                    ForEach(indicesOf: item.childItems) { index in
                        CheckListItemView(item: $item.childItems[index])
                    }
                }
            }
        }
        .onAppear { expanded = !item.childItems.isEmpty }
    }

    var itemLabel: some View {
        HStack {
            Image(systemName: "circle.dotted")
            TextField("Checklist Item", text: $item.title)
            Spacer()
        }
    }

    func newChildElement() {
        item.childItems.append(.init(title: "Untitled Item"))
        expanded = true
    }
}
