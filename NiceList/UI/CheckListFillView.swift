//
//  CheckListFillView.swift
//  NiceList
//
//  Created by Kai Quan Tay on 21/12/26.
//

/*
import SwiftUI

struct CheckListFillView: View {
    @Binding var fillable: FillableCheckList

    var body: some View {
        List {
            ForEach(indicesOf: fillable.template.items) { index in
                CheckListFillItemView(item: $fillable.template.items[index])
            }
        }
        .navigationTitle(fillable.template.name)
    }
}

struct CheckListFillItemView: View {
    @State var expanded: Bool = false
    @Binding var item: CheckItem

    var body: some View {
        Group {
            if item.childItems.isEmpty {
                itemLabel
            } else {
                DisclosureGroup(isExpanded: $expanded) {
                    itemLabel
                } label: {
                    ForEach(indicesOf: item.childItems) { index in
                        CheckListFillItemView(item: $item.childItems[index])
                    }
                }
            }
        }
        .onAppear { expanded = !item.childItems.isEmpty }
    }

    var itemLabel: some View {
        HStack {
            Image(systemName: item.completed ? "checkmark.circle.fill" : "circle")
                .contentTransition(.symbolEffect)
                .animation(.default, value: item.completed)
            Text(item.title)
            Spacer()
        }
        .onTapGesture {
            item.completed.toggle()
        }
    }
}
*/
