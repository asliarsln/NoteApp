//
//  TaskFormView.swift
//  firstapple
//
//  Created by Aslı Arslan on 19/4/26.
//

import SwiftUI

enum FormMode {
    case add
    case addOn(Date)
    case edit(Task)
}

struct TaskFormView: View {
    @EnvironmentObject var store: TaskStore
    @Environment(\.dismiss) var dismiss
    let mode: FormMode

    @State private var title: String = ""
    @State private var notes: String = ""
    @State private var dueDate: Date = Date()
    @State private var priority: Priority = .medium
    @State private var showDeleteAlert = false

    private var isEdit: Bool { if case .edit = mode { return true }; return false }

    var body: some View {
        NavigationStack {
            Form {
                Section("Görev") {
                    TextField("Başlık", text: $title)
                    TextField("Notlar (isteğe bağlı)", text: $notes, axis: .vertical)
                        .lineLimit(3...5)
                }
                Section("Tarih & Öncelik") {
                    DatePicker("Tarih", selection: $dueDate, displayedComponents: .date)
                        .environment(\.locale, Locale(identifier: "tr_TR"))
                    Picker("Öncelik", selection: $priority) {
                        ForEach(Priority.allCases) { p in
                            Label(p.rawValue, systemImage: p.sfSymbol).tag(p)
                        }
                    }
                }
                if isEdit {
                    Section {
                        Button(role: .destructive) { showDeleteAlert = true } label: {
                            HStack { Spacer(); Text("Görevi Sil"); Spacer() }
                        }
                    }
                }
            }
            .navigationTitle(isEdit ? "Görevi Düzenle" : "Yeni Görev")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("İptal") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Kaydet") { save() }
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                        .fontWeight(.semibold)
                }
            }
            .alert("Görevi Sil", isPresented: $showDeleteAlert) {
                Button("Sil", role: .destructive) {
                    if case .edit(let task) = mode { store.delete(task) }
                    dismiss()
                }
                Button("İptal", role: .cancel) {}
            } message: {
                Text("Bu görev kalıcı olarak silinecek.")
            }
        }
        .onAppear { populate() }
    }

    private func populate() {
        switch mode {
        case .add:
            dueDate = Date()
        case .addOn(let date):
            dueDate = date
        case .edit(let task):
            title = task.title
            notes = task.notes
            dueDate = task.dueDate
            priority = task.priority
        }
    }

    private func save() {
        let t = title.trimmingCharacters(in: .whitespaces)
        switch mode {
        case .add, .addOn:
            store.add(Task(title: t, notes: notes, dueDate: dueDate, priority: priority))
        case .edit(let existing):
            var u = existing
            u.title = t
            u.notes = notes
            u.dueDate = dueDate
            u.priority = priority
            store.update(u)
        }
        dismiss()
    }
}
