//
//  CalendarView.swift
//  firstapple
//
//  Created by Aslı Arslan on 19/4/26.
//

import SwiftUI

struct CalendarView: View {
    @EnvironmentObject var store: TaskStore
    @State private var selectedDate: Date = Date()
    @State private var displayedMonth: Date = Date()
    @State private var selectedTask: Task? = nil
    @State private var showAddTask = false

    private let cal = Calendar.current
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 7)
    private let weekdaySymbols = ["Pt","Sa","Ça","Pe","Cu","Ct","Pz"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    monthHeader.padding(.horizontal).padding(.top, 8)

                    HStack {
                        ForEach(weekdaySymbols, id: \.self) { d in
                            Text(d).font(.caption2).foregroundStyle(.secondary).frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal, 8).padding(.vertical, 6)

                    LazyVGrid(columns: columns, spacing: 4) {
                        ForEach(Array(daysInGrid().enumerated()), id: \.offset) { _, date in
                            if let date {
                                DayCell(
                                    date: date,
                                    isSelected: cal.isDate(date, inSameDayAs: selectedDate),
                                    isToday: cal.isDateInToday(date),
                                    intensity: store.intensity(for: date)
                                )
                                .onTapGesture {
                                    withAnimation(.easeInOut(duration: 0.18)) { selectedDate = date }
                                }
                            } else {
                                Color.clear.aspectRatio(1, contentMode: .fit)
                            }
                        }
                    }
                    .padding(.horizontal, 8).padding(.bottom, 12)

                    Divider()
                    selectedDayTasks.padding(.top, 4)
                }
            }
            .navigationTitle(monthTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showAddTask = true } label: { Image(systemName: "plus") }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("Bugün") {
                        withAnimation { displayedMonth = Date(); selectedDate = Date() }
                    }
                }
            }
            .sheet(isPresented: $showAddTask) { TaskFormView(mode: .addOn(selectedDate)) }
            .sheet(item: $selectedTask) { task in TaskFormView(mode: .edit(task)) }
        }
    }

    private var monthHeader: some View {
        HStack {
            Button {
                withAnimation { displayedMonth = cal.date(byAdding: .month, value: -1, to: displayedMonth) ?? displayedMonth }
            } label: { Image(systemName: "chevron.left").font(.title3) }
            Spacer()
            Text(monthTitle).font(.headline)
            Spacer()
            Button {
                withAnimation { displayedMonth = cal.date(byAdding: .month, value: 1, to: displayedMonth) ?? displayedMonth }
            } label: { Image(systemName: "chevron.right").font(.title3) }
        }
        .padding(.bottom, 8)
    }

    private var selectedDayTasks: some View {
        let tasks = store.tasksOn(selectedDate).sorted { $0.priority.sortValue < $1.priority.sortValue }
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(dayLabel(selectedDate)).font(.subheadline).bold()
                    .padding(.horizontal).padding(.top, 12).padding(.bottom, 6)
                Spacer()
                Text("\(tasks.count) görev").font(.caption).foregroundStyle(.secondary)
                    .padding(.horizontal).padding(.top, 12)
            }
            if tasks.isEmpty {
                Text("Bu gün için görev yok").font(.subheadline).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center).padding(.vertical, 24)
            } else {
                ForEach(tasks) { task in
                    CalendarTaskRow(task: task)
                        .padding(.horizontal).padding(.vertical, 8)
                        .contentShape(Rectangle())
                        .onTapGesture { selectedTask = task }
                    if task.id != tasks.last?.id { Divider().padding(.leading) }
                }
            }
        }
    }

    private var monthTitle: String {
        let fmt = DateFormatter(); fmt.dateFormat = "MMMM yyyy"
        fmt.locale = Locale(identifier: "tr_TR")
        return fmt.string(from: displayedMonth).capitalized
    }

    private func dayLabel(_ date: Date) -> String {
        if cal.isDateInToday(date) { return "Bugün" }
        let fmt = DateFormatter(); fmt.dateStyle = .long; fmt.locale = Locale(identifier: "tr_TR")
        return fmt.string(from: date)
    }

    private func daysInGrid() -> [Date?] {
        guard let monthInterval = cal.dateInterval(of: .month, for: displayedMonth),
              let firstWeekday = cal.dateComponents([.weekday], from: monthInterval.start).weekday
        else { return [] }
        let offset = (firstWeekday + 5) % 7
        var days: [Date?] = Array(repeating: nil, count: offset)
        var current = monthInterval.start
        while current < monthInterval.end {
            days.append(current)
            current = cal.date(byAdding: .day, value: 1, to: current)!
        }
        while days.count % 7 != 0 { days.append(nil) }
        return days
    }
}

struct DayCell: View {
    let date: Date; let isSelected: Bool; let isToday: Bool; let intensity: Int

    /// Daire dolgu rengi: seçili → tam mavi, yoğunluğa göre yarı saydam renk, 0 → şeffaf
    private var backgroundFill: Color {
        if isSelected { return .accentColor }
        switch intensity {
        case 1:  return Color.green.opacity(0.35)
        case 2:  return Color.yellow.opacity(0.55)
        default: return intensity >= 3 ? Color.red.opacity(0.38) : .clear
        }
    }

    /// Gün numarası rengi: seçili veya yoğunluk varsa beyaz, bugünse accent, geri kalan primary
    private var dayTextColor: Color {
        if isSelected || intensity > 0 { return .white }
        if isToday { return .accentColor }
        return .primary
    }

    var body: some View {
        ZStack {
            Circle().fill(backgroundFill)
            if isToday && !isSelected {
                Circle().strokeBorder(Color.accentColor, lineWidth: 1.5)
            }
            Text("\(Calendar.current.component(.day, from: date))")
                .font(.subheadline)
                .fontWeight(isToday ? .semibold : .regular)
                .foregroundStyle(dayTextColor)
        }
        .aspectRatio(1, contentMode: .fit)
    }
}

struct CalendarTaskRow: View {
    @EnvironmentObject var store: TaskStore
    let task: Task

    var body: some View {
        HStack(spacing: 12) {
            RoundedRectangle(cornerRadius: 3).fill(task.priority.color).frame(width: 3, height: 36)
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title).font(.subheadline)
                    .strikethrough(task.isCompleted).foregroundStyle(task.isCompleted ? .secondary : .primary)
                if !task.notes.isEmpty {
                    Text(task.notes).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            Spacer()
            Button {
                withAnimation { store.toggle(task) }
            } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(task.isCompleted ? .green : .secondary)
            }
            .buttonStyle(.plain)
        }
    }
}
