//
//  CheckListCreateView.swift
//  NiceList
//
//  Created by Kai Quan Tay on 21/12/26.
//

/*
import SwiftUI

struct CheckListCreateView: View {
    @Binding var checkList: CheckList

    var body: some View {
//        List {
//            Section {
//                // header
//                HStack {
//                    Text("Name")
//                }
//
//                ForEach($checkList.items) { $item in
//                    CheckListItemView(
//                        item: $item,
//                        delete: { checkList.items.removeAll(where: { $0.id == item.id }) },
//                        depth: 0
//                    )
//                }
//            }
//        }
//        .listStyle(.inset)
//        .alternatingRowBackgrounds()
        CheckListTableView(checkList: $checkList)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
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

struct CheckListTableView: NSViewRepresentable {
    typealias NSViewType = NSScrollView

    @Binding var checkList: CheckList

    class Coordinator: NSObject, NSOutlineViewDelegate, NSOutlineViewDataSource {
        var checkList: Binding<CheckList>

        init(checkList: Binding<CheckList>) {
            self.checkList = checkList
        }

        func outlineView(_ outlineView: NSOutlineView, numberOfChildrenOfItem item: Any?) -> Int {
            if item == nil {
                // return top-level values
                return checkList.wrappedValue.items.count
            }
            guard let item = item as? Binding<CheckItem> else { return 0 }
            return item.wrappedValue.childItems.count
        }
        func outlineView(_ outlineView: NSOutlineView, child index: Int, ofItem item: Any?) -> Any {
            if item == nil {
                // return top-level values
                return checkList.items[index]
            }
            guard let item = item as? Binding<CheckItem> else { return "" } // give up
            return item.childItems[index]
        }
        func outlineView(_ outlineView: NSOutlineView, isItemExpandable item: Any) -> Bool {
            guard let item = item as? Binding<CheckItem> else { return false }
            return !item.wrappedValue.childItems.isEmpty
        }
        func outlineView(_ outlineView: NSOutlineView, viewFor tableColumn: NSTableColumn?, item: Any) -> NSView? {
            guard let tableColumn, let item = item as? Binding<CheckItem> else { return nil }
            if tableColumn.identifier.rawValue == "name" {
                let field = BindingTextField(stringBinding: item.title)
                return field
            } else if tableColumn.identifier.rawValue == "isChecked" {
                let check = BindingCheckbox(isOn: item.completed)
                return check
            }

            return nil
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(checkList: $checkList)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        let view = NSOutlineView()
        scrollView.documentView = view
        view.style = .inset
        view.usesAlternatingRowBackgroundColors = true

        let checkedColumn = NSTableColumn()
        checkedColumn.title = "Checked"
        checkedColumn.identifier = .init("isChecked")
        let nameColumn = NSTableColumn()
        nameColumn.title = "Name"
        nameColumn.identifier = .init("name")
        view.addTableColumn(checkedColumn)
        view.addTableColumn(nameColumn)

        view.delegate = context.coordinator
        view.dataSource = context.coordinator
        view.reloadItem(nil)
        return scrollView
    }

    func updateNSView(_ nsView: NSScrollView, context: Context) {
        guard let view = nsView.documentView as? NSOutlineView else { return }
        context.coordinator.checkList = $checkList
        view.reloadData()
    }
}

class BindingTextField: NSTextField, NSTextFieldDelegate {
    var stringBinding: Binding<String>

    override var stringValue: String {
        get { stringBinding.wrappedValue }
        set { stringBinding.wrappedValue = newValue }
    }
    override var delegate: (any NSTextFieldDelegate)? {
        get { self }
        set {}
    }

    init(stringBinding: Binding<String>) {
        self.stringBinding = stringBinding
        super.init(frame: .zero)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func textDidEndEditing(_ notification: Notification) {
        stringBinding.wrappedValue = self.stringValue
    }

    override func textDidChange(_ notification: Notification) {
//        stringBinding.wrappedValue = self.stringValue
    }
}

class BindingCheckbox: NSButton {
    var boolBinding: Binding<Bool>

    init(isOn: Binding<Bool>) {
        boolBinding = isOn
        super.init(frame: .zero)
        setButtonType(.switch)
        self.action = #selector(onPress)
        self.target = self
        self.title = ""
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @objc
    func onPress() {
        boolBinding.wrappedValue = self.state == .on
    }
}
*/
