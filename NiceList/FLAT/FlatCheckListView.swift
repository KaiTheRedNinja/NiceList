//
//  FlatCheckListView.swift
//  NiceList
//
//  Created by Kai Quan Tay on 27/12/26.
//

import SwiftUI

enum EditMode {
    /// The checklist can be edited, but not filled out
    case editible
    /// The checklist can be filled out, but not edited
    case fillable
    /// The checklist cannot be edited or filled out
    case locked
}

struct FlatCheckListView: View {
    @Binding var checkList: FlatCheckList
    var editMode: EditMode
    var copyChecklist: () -> Void
    var resetChecklist: () -> Void

    @State private var showEditModal: Bool = false

    var body: some View {
        List {
            Section {
                // header
                HStack(spacing: 5) {
                    if editMode == .fillable {
                        Text("Done?")
                            .frame(width: doneWidth, alignment: .center)
                        Divider()
                    }
                    Text("Checklist Item")

                    Spacer()
                }
                .bold()

                ForEach($checkList.items) { $item in
                    FlatCheckListItemView(
                        item: $item,
                        editMode: editMode,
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

            ToolbarItem(placement: .primaryAction) {
                Button {
                    if editMode != .editible {
                        showEditModal = true
                    }
                } label: {
                    Image(systemName: "pencil")
                }
                .glassEffect(editMode == .editible ? .regular.tint(.accentColor) : .regular)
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
        .alert("You cannot edit a checklist that has been filled out", isPresented: $showEditModal) {
            Button("Create and Edit a Copy") {
                copyChecklist()
            }
            Button("Remove all filled instances", role: .destructive) {
                resetChecklist()
            }
        }
    }
}

struct FlatCheckListItemView: View {
    @State var hovering: Bool = false
    @Binding var item: FlatCheckListItem
    var editMode: EditMode
    var delete: () -> Void
    var newItemUnder: () -> Void

    var body: some View {
        HStack(spacing: 5) {
            if editMode == .fillable {
                Button {
                    withAnimation {
                        item.isComplete.toggle()
                    }
                } label: {
                    Image(systemName: item.isComplete ? "checkmark.app.fill" : "app")
                        .contentTransition(.symbolEffect)
                        .foregroundStyle(.secondary)
                        .frame(width: doneWidth, alignment: .center)
                        .background {
                            Color.white.opacity(0.001) // for the hitbox
                        }
                }
                .buttonStyle(.plain)
                Divider()
            }
            if editMode == .editible {
                TextField("Checklist Item", text: $item.title)
                    .textFieldStyle(.roundedBorder)
            } else {
                Text(item.title)
            }
            Spacer()

            if editMode == .editible {
                Image(systemName: "plus")
                    .foregroundStyle(Color.accentColor)
                    .opacity(hovering ? 1 : 0)
                    .onTapGesture { newItemUnder() }
            }
        }
        .listRowSeparator(.hidden)
        .onHover(perform: { hovering = $0 })
        .contextMenu {
            if editMode == .editible {
                Button("Delete") {
                    delete()
                }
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
            Section("Filled Checklists") {
                ForEach(container.fillouts.reversed()) { fillout in
                    HStack {
                        Text(fillout.fillDate.formatted())
                        Spacer()
                        Text("\(fillout.template.completedItems)/\(fillout.template.items.count)")
                    }
                    .tag(fillout.instanceId)
                    .contextMenu {
                        Button("Copy as Markdown") {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(fillout.asMarkdownString(), forType: .string)
                        }
                    }
                }
            }
        }
        .overlay(alignment: .bottom) {
            Button {
                selectedChecklistFillID = manager.createBlankFillout(forCheckListId: container.id)
            } label: {
                Text("New Filled Instance")
                    .frame(minWidth: 30, maxWidth: .infinity)
                    .frame(height: 30)
            }
            .padding(10)
        }
    }
}
