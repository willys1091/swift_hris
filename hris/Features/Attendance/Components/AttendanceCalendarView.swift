import SwiftUI
import UIKit

enum AttendanceCalendarMarker {
    case dot(UIColor)
    case bar(UIColor)
}

struct AttendanceCalendarView: UIViewRepresentable {
    @Binding var focusedMonth: Foundation.Date
    @Binding var selectedDay: Foundation.Date?
    let revision: Int
    let markers: (Foundation.Date) -> [AttendanceCalendarMarker]

    private var calendar: Calendar {
        var value = Calendar(identifier: .gregorian)
        value.firstWeekday = 2
        return value
    }

    private var availableRange: DateInterval {
        let start = calendar.date(from: DateComponents(year: 2020, month: 1, day: 1)) ?? .distantPast
        let end = calendar.date(from: DateComponents(year: 2030, month: 12, day: 31)) ?? .distantFuture
        return DateInterval(start: start, end: end)
    }

    func makeUIView(context: Context) -> UICalendarView {
        let view = UICalendarView()
        view.calendar = calendar
        view.locale = Locale(identifier: L10n.localeIdentifier)
        view.availableDateRange = availableRange
        view.tintColor = UIColor(AppColors.primary)
        view.delegate = context.coordinator
        let selection = UICalendarSelectionSingleDate(delegate: context.coordinator)
        if let selectedDay {
            selection.selectedDate = calendar.dateComponents([.year, .month, .day], from: selectedDay)
        }
        view.selectionBehavior = selection
        view.visibleDateComponents = calendar.dateComponents([.year, .month], from: focusedMonth)
        view.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        return view
    }

    func updateUIView(_ uiView: UICalendarView, context: Context) {
        context.coordinator.parent = self
        let locale = Locale(identifier: L10n.localeIdentifier)
        if uiView.locale != locale {
            uiView.locale = locale
        }
        let targetMonth = calendar.dateComponents([.year, .month], from: focusedMonth)
        let visible = uiView.visibleDateComponents
        if visible.year != targetMonth.year || visible.month != targetMonth.month {
            uiView.visibleDateComponents = targetMonth
        }
        if let selection = uiView.selectionBehavior as? UICalendarSelectionSingleDate {
            let currentDate = selection.selectedDate.flatMap { calendar.date(from: $0) }
            let needsSync: Bool
            switch (currentDate, selectedDay) {
            case (nil, nil):
                needsSync = false
            case let (current?, target?):
                needsSync = !calendar.isDate(current, inSameDayAs: target)
            default:
                needsSync = true
            }
            if needsSync {
                selection.selectedDate = selectedDay.map { calendar.dateComponents([.year, .month, .day], from: $0) }
            }
        }
        uiView.reloadDecorations(forDateComponents: visibleMonthDayComponents(uiView), animated: true)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    private func visibleMonthDayComponents(_ uiView: UICalendarView) -> [DateComponents] {
        let visible = uiView.visibleDateComponents
        guard
            let monthStart = calendar.date(from: DateComponents(year: visible.year, month: visible.month, day: 1)),
            let range = calendar.range(of: .day, in: .month, for: monthStart)
        else { return [] }
        return range.map { DateComponents(year: visible.year, month: visible.month, day: $0) }
    }

    final class Coordinator: NSObject, UICalendarViewDelegate, UICalendarSelectionSingleDateDelegate {
        var parent: AttendanceCalendarView

        init(parent: AttendanceCalendarView) {
            self.parent = parent
        }

        func calendarView(
            _ calendarView: UICalendarView,
            decorationFor dateComponents: DateComponents
        ) -> UICalendarView.Decoration? {
            guard let day = parent.calendar.date(from: dateComponents) else { return nil }
            let markers = parent.markers(day)
            guard !markers.isEmpty else { return nil }
            if markers.count == 1, case .dot(let color) = markers[0] {
                return .default(color: color, size: .small)
            }
            return .customView {
                let stack = UIStackView()
                stack.axis = .horizontal
                stack.alignment = .center
                stack.spacing = 3
                for marker in markers {
                    let view = UIView()
                    let size: CGSize
                    switch marker {
                    case .dot(let color):
                        view.backgroundColor = color
                        size = CGSize(width: 6, height: 6)
                    case .bar(let color):
                        view.backgroundColor = color
                        size = CGSize(width: 12, height: 4)
                    }
                    view.layer.cornerRadius = size.height / 2
                    view.translatesAutoresizingMaskIntoConstraints = false
                    NSLayoutConstraint.activate([
                        view.widthAnchor.constraint(equalToConstant: size.width),
                        view.heightAnchor.constraint(equalToConstant: size.height)
                    ])
                    stack.addArrangedSubview(view)
                }
                return stack
            }
        }

        func calendarView(
            _ calendarView: UICalendarView,
            didChangeVisibleDateComponentsFrom previousDateComponents: DateComponents
        ) {
            guard let month = parent.calendar.date(from: calendarView.visibleDateComponents) else { return }
            if !parent.calendar.isDate(month, equalTo: parent.focusedMonth, toGranularity: .month) {
                parent.focusedMonth = month
            }
        }

        func dateSelection(_ selection: UICalendarSelectionSingleDate, didSelectDate dateComponents: DateComponents?) {
            guard let dateComponents, let day = parent.calendar.date(from: dateComponents) else {
                parent.selectedDay = nil
                return
            }
            parent.selectedDay = day
            parent.focusedMonth = day
        }
    }
}
