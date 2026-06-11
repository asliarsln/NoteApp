//
//  TaskListView.swift
//  firstapple
//
//  Created by Aslı Arslan on 19/4/26.
//

import SwiftUI

struct TaskListView: View {
    @EnvironmentObject var store: TaskStore
    @State private var sortOption: SortOption = .date
    @State private var showAddTask = false
    @State private var selectedTask: Task? = nil
    @State private var showCompleted = false

    var sortedTasks: [Task] {
        let filtered = showCompleted ? store.tasks : store.tasks.filter { !$0.isCompleted }
        switch sortOption {
        case .date:     return filtered.sorted { $0.dueDate < $1.dueDate }
        case .priority: return filtered.sorted { $0.priority.sortValue < $1.priority.sortValue }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        Picker("Sıralama", selection: $sortOption) {
                            ForEach(SortOption.allCases) { opt in
                                Text(opt.rawValue).tag(opt)
                            }
                        }
                        .pickerStyle(.segmented)
                        Spacer()
                        Button {
                            withAnimation { showCompleted.toggle() }
                        } label: {
                            Image(systemName: showCompleted ? "checkmark.circle.fill" : "checkmark.circle")
                            .foregroundStyle(showCompleted ? Color.accentColor : Color.secondary)                        }
                        .buttonStyle(.plain)
                    }
                }
                .listRowBackground(Color.clear)
                ForEach(groupedSections(), id: \.0) { section in
                    Section(header: Text(section.0).font(.footnote).foregroundStyle(.secondary)) {
                        ForEach(section.1) { task in
                            TaskRow(task: task)
                                .contentShape(Rectangle())
                                .onTapGesture { selectedTask = task }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        withAnimation { store.delete(task) }
                                    } label: {
                                        Label("Sil", systemImage: "trash")
                                    }
                                }
                                .swipeActions(edge: .leading) {
                                    Button {
                                        withAnimation { store.toggle(task) }
                                    } label: {
                                        Label(task.isCompleted ? "Geri Al" : "Tamamla",
                                              systemImage: task.isCompleted ? "arrow.uturn.backward" : "checkmark")
                                    }
                                    .tint(.green)
                                }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Görevler")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showAddTask = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showAddTask) { TaskFormView(mode: .add) }
            .sheet(item: $selectedTask) { task in TaskFormView(mode: .edit(task)) }
        }
    }

    private func groupedSections() -> [(String, [Task])] {
        switch sortOption {
        case .date:
            let cal = Calendar.current
            var groups: [(String, [Task])] = []
            var seen: Set<String> = []
            for task in sortedTasks {
                let label: String
                if cal.isDateInToday(task.dueDate)         { label = "Bugün" }
                else if cal.isDateInTomorrow(task.dueDate) { label = "Yarın" }
                else {
                    let fmt = DateFormatter()
                    fmt.dateStyle = .medium
                    fmt.locale = Locale(identifier: "tr_TR")
                    label = fmt.string(from: task.dueDate)
                }
                if !seen.contains(label) { seen.insert(label); groups.append((label, [])) }
                if let idx = groups.firstIndex(where: { $0.0 == label }) { groups[idx].1.append(task) }
            }
            return groups
        case .priority:
            return Priority.allCases.compactMap { p in
                let tasks = sortedTasks.filter { $0.priority == p }
                return tasks.isEmpty ? nil : (p.rawValue, tasks)
            }
        }
    }
}

struct TaskRow: View {
    @EnvironmentObject var store: TaskStore
    let task: Task

    var body: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(.spring(duration: 0.3)) { store.toggle(task) }
            } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(task.isCompleted ? .green : .secondary)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .font(.body)
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(task.isCompleted ? .secondary : .primary)
                HStack(spacing: 6) {
                    Image(systemName: task.priority.sfSymbol)
                        .font(.caption)
                        .foregroundStyle(task.priority.color)
                    Text(task.priority.rawValue)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if !task.notes.isEmpty {
                        Text("·").foregroundStyle(.secondary)
                        Text(task.notes)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            Spacer()
            Text(relativeDate(task.dueDate))
                .font(.caption2)
                .foregroundStyle(isOverdue(task) ? .red : .secondary)
        }
        .padding(.vertical, 2)
    }

    private func relativeDate(_ date: Date) -> String {
        let cal = Calendar.current
        if cal.isDateInToday(date)     { return "Bugün" }
        if cal.isDateInTomorrow(date)  { return "Yarın" }
        if cal.isDateInYesterday(date) { return "Dün" }
        let fmt = DateFormatter(); fmt.dateFormat = "d MMM"
        fmt.locale = Locale(identifier: "tr_TR")
        return fmt.string(from: date)
    }

    private func isOverdue(_ task: Task) -> Bool {
        !task.isCompleted && task.dueDate < Calendar.current.startOfDay(for: Date())
    }
}
