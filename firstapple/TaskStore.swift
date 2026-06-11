//
//  TaskStore.swift
//  firstapple
//
//  Created by Aslı Arslan on 19/4/26.
//

import Foundation
import Combine

class TaskStore: ObservableObject {
    @Published var tasks: [Task] = [] {
        didSet { save() }
    }

    private let key = "planner_tasks"

    init() { load() }

    func add(_ task: Task)    { tasks.append(task) }
    func update(_ task: Task) { if let i = tasks.firstIndex(where: { $0.id == task.id }) { tasks[i] = task } }
    func delete(_ task: Task) { tasks.removeAll { $0.id == task.id } }
    func toggle(_ task: Task) { if let i = tasks.firstIndex(where: { $0.id == task.id }) { tasks[i].isCompleted.toggle() } }

    func tasksOn(_ date: Date) -> [Task] {
        tasks.filter { Calendar.current.isDate($0.dueDate, inSameDayAs: date) }
    }

    func intensity(for date: Date) -> Int {
        tasksOn(date).filter { !$0.isCompleted }.count
    }

    private func save() {
        if let data = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([Task].self, from: data) {
            tasks = decoded
        } else {
            tasks = Self.sampleTasks()
        }
    }

    static func sampleTasks() -> [Task] {
        let cal = Calendar.current
        let today = Date()
        return [
            Task(title: "Haftalık raporu tamamla",  notes: "Q2 rakamlarını ekle",  dueDate: today,                                          priority: .high),
            Task(title: "Proje sunumu hazırla",      notes: "Slaytlar + demo",      dueDate: cal.date(byAdding: .day, value: 1, to: today)!, priority: .high),
            Task(title: "E-postaları yanıtla",       notes: "",                     dueDate: today,                                          priority: .medium),
            Task(title: "Ekip toplantısı",           notes: "Pazartesi 10:00",      dueDate: cal.date(byAdding: .day, value: 2, to: today)!, priority: .medium),
            Task(title: "Belgeleri arşivle",         notes: "",                     dueDate: cal.date(byAdding: .day, value: 3, to: today)!, priority: .low),
            Task(title: "Kitap oku",                 notes: "Clean Code - 2 bölüm", dueDate: cal.date(byAdding: .day, value: 1, to: today)!, priority: .low),
            Task(title: "Müşteri araması",           notes: "Teknik detaylar",      dueDate: cal.date(byAdding: .day, value: 4, to: today)!, priority: .high),
        ]
    }
}
