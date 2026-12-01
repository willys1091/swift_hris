import SwiftUI

enum PerformanceTab: Hashable {
    case tasks
    case results
}

struct PerformanceResultRoute: Hashable {
    let id: Int
}

struct PerformanceScreen: View {
    private struct TaskGroup: Identifiable {
        let id: Int
        let cycle: PerformanceCycle?
        var tasks: [PerformanceTask]
        var sent = 0
        var total = 0

        var isHistory: Bool {
            guard let status = cycle?.status?.lowercased(), !status.isEmpty else { return false }
            return status != "open"
        }
    }

    @Environment(PerformanceViewModel.self) private var viewModel

    @State private var tab: PerformanceTab
    @State private var selectedTask: PerformanceTask?
    @State private var selectedResult: PerformanceResult?
    @State private var hasAppeared = false
    @State private var showHistory = false
    private let autoLoad: Bool

    init(initialTab: PerformanceTab = .tasks, autoLoad: Bool = true) {
        _tab = State(initialValue: initialTab)
        self.autoLoad = autoLoad
    }

    var body: some View {
        VStack(spacing: 0) {
            tabPicker
            if tab == .tasks {
                filterChips
            }
            Group {
                switch tab {
                case .tasks: tasksContent
                case .results: resultsContent
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(AppColors.background)
        .navigationTitle(L10n.Performance.title)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
        .navigationDestination(item: $selectedTask) { task in
            PerformanceFormScreen(taskId: task.id)
        }
        .navigationDestination(item: $selectedResult) { result in
            PerformanceResultScreen(resultId: result.id)
        }
        .task {
            guard autoLoad else { return }
            if !hasAppeared {
                hasAppeared = true
                viewModel.prepareForAppear()
            }
            async let tasks: Void = viewModel.fetchTasks()
            async let results: Void = viewModel.fetchResults()
            _ = await (tasks, results)
        }
    }

    private var tabPicker: some View {
        Picker(L10n.Performance.title, selection: $tab) {
            Text(viewModel.pendingCount > 0 ? L10n.Performance.tabTasksCount(viewModel.pendingCount) : L10n.Performance.tabTasks)
                .tag(PerformanceTab.tasks)
            Text(L10n.Performance.tabResults)
                .tag(PerformanceTab.results)
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .padding(EdgeInsets(top: 16, leading: 16, bottom: 4, trailing: 16))
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(PerformanceTaskFilter.allCases) { filter in
                    chip(filter)
                }
                InfoHint(
                    title: L10n.Performance.statusLegend,
                    message: "",
                    items: [
                        InfoHintItem(label: L10n.Performance.taskStatus("pending", fallback: nil), text: L10n.Performance.Tip.gStPending),
                        InfoHintItem(label: L10n.Performance.taskStatus("draft", fallback: nil), text: L10n.Performance.Tip.gStDraft),
                        InfoHintItem(label: L10n.Performance.taskStatus("submitted", fallback: nil), text: L10n.Performance.Tip.gStSent)
                    ]
                )
            }
            .padding(.horizontal, 16)
        }
        .frame(height: 38)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    private func chip(_ filter: PerformanceTaskFilter) -> some View {
        FilterChip(title: filterLabel(filter), isSelected: viewModel.taskFilter == filter) {
            viewModel.setTaskFilter(filter)
        }
    }

    private func filterLabel(_ filter: PerformanceTaskFilter) -> String {
        switch filter {
        case .todo: L10n.Performance.filterTodo
        case .done: L10n.Performance.filterDone
        }
    }

    @ViewBuilder
    private var tasksContent: some View {
        if let error = viewModel.tasksError, viewModel.tasks.isEmpty {
            PerformanceErrorState(message: error) { await viewModel.fetchTasks() }
        } else if viewModel.isLoadingTasks && viewModel.tasks.isEmpty {
            skeleton { PerformanceTaskCard(task: .placeholder) }
        } else if viewModel.visibleTasks.isEmpty {
            emptyState(
                icon: viewModel.taskFilter == .todo ? "checkmark.circle" : "tray",
                title: viewModel.taskFilter == .todo ? L10n.Performance.emptyTodoTitle : L10n.Performance.emptyDoneTitle,
                message: viewModel.taskFilter == .todo ? L10n.Performance.emptyTodoMessage : L10n.Performance.emptyDoneMessage
            ) {
                await viewModel.fetchTasks()
            }
        } else {
            taskList
        }
    }

    private static func statusRank(_ status: String) -> Int {
        switch status {
        case "draft": 0
        case "pending": 1
        default: 2
        }
    }

    private var taskGroups: [TaskGroup] {
        var groups: [TaskGroup] = []
        for task in viewModel.tasks {
            let key = task.cycle?.id ?? 0
            let index: Int
            if let found = groups.firstIndex(where: { $0.id == key }) {
                index = found
            } else {
                groups.append(TaskGroup(id: key, cycle: task.cycle, tasks: []))
                index = groups.count - 1
            }
            groups[index].total += 1
            if task.isSubmitted {
                groups[index].sent += 1
            }
            if viewModel.taskFilter.includes(task) {
                groups[index].tasks.append(task)
            }
        }
        return groups
            .filter { !$0.tasks.isEmpty }
            .map { group in
                var sorted = group
                sorted.tasks = group.tasks.enumerated()
                    .sorted { lhs, rhs in
                        let left = Self.statusRank(lhs.element.status)
                        let right = Self.statusRank(rhs.element.status)
                        return left == right ? lhs.offset < rhs.offset : left < right
                    }
                    .map(\.element)
                return sorted
            }
    }

    private var taskList: some View {
        let groups = taskGroups
        let current = groups.filter { !$0.isHistory }
        let history = groups
            .filter(\.isHistory)
            .sorted { ($0.cycle?.periodEnd ?? "") > ($1.cycle?.periodEnd ?? "") }
        let historyCount = history.reduce(0) { $0 + $1.tasks.count }
        return ScrollView {
            LazyVStack(alignment: .leading, spacing: 12) {
                ForEach(current) { group in
                    groupView(group)
                }
                if !history.isEmpty {
                    historyToggle(historyCount)
                    if showHistory {
                        ForEach(history) { group in
                            groupView(group)
                        }
                    }
                }
            }
            .padding(EdgeInsets(top: 8, leading: 16, bottom: 24, trailing: 16))
        }
        .refreshable {
            await viewModel.fetchTasks()
        }
    }

    @ViewBuilder
    private func groupView(_ group: TaskGroup) -> some View {
        groupHeader(group)
        ForEach(group.tasks) { task in
            PerformanceTaskCard(task: task) {
                selectedTask = task
            }
        }
    }

    private func historyToggle(_ count: Int) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                showHistory.toggle()
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "clock.arrow.circlepath")
                    .appFont(14, weight: .semibold)
                Text(L10n.Performance.Guide.pHistory(count: count))
                    .appFont(14, weight: .bold)
                Spacer(minLength: 0)
                Image(systemName: "chevron.down")
                    .appFont(12, weight: .bold)
                    .rotationEffect(.degrees(showHistory ? 180 : 0))
            }
            .foregroundStyle(AppColors.textBody)
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .hrisCard(cornerRadius: 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .padding(.top, 8)
        .accessibilityValue(showHistory ? L10n.Common.showLess : L10n.Common.showMore)
    }

    @ViewBuilder
    private func groupHeader(_ group: TaskGroup) -> some View {
        if let cycle = group.cycle {
            VStack(alignment: .leading, spacing: 2) {
                Text(cycle.name)
                    .appFont(15, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
                    .accessibilityAddTraits(.isHeader)
                HStack(spacing: 2) {
                    InfoHint(title: L10n.Performance.deadline, message: L10n.Performance.Tip.gWindow) {
                        Text(PerformanceStyle.period(cycle.reviewStart, cycle.reviewEnd))
                            .appFont(12)
                            .foregroundStyle(AppColors.grey)
                    }
                    Spacer(minLength: 8)
                    InfoHint(message: L10n.Performance.Tip.gStSent) {
                        Text(L10n.Performance.Guide.pCycleCount(done: group.sent, total: group.total))
                            .appFont(12, weight: .semibold)
                            .monospacedDigit()
                            .foregroundStyle(group.sent == group.total ? AppStatus.approved : AppColors.textBody)
                    }
                }
            }
            .padding(.top, 8)
        }
    }

    @ViewBuilder
    private var resultsContent: some View {
        if let error = viewModel.resultsError, viewModel.results.isEmpty {
            PerformanceErrorState(message: error) { await viewModel.fetchResults() }
        } else if viewModel.isLoadingResults && viewModel.results.isEmpty {
            skeleton { PerformanceResultCard(result: .placeholder) }
        } else if viewModel.results.isEmpty {
            emptyState(
                icon: "chart.bar.doc.horizontal",
                title: L10n.Performance.emptyResultsTitle,
                message: L10n.Performance.emptyResultsMessage
            ) {
                await viewModel.fetchResults()
            }
        } else {
            resultList
        }
    }

    private var resultList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.results) { result in
                    Button {
                        selectedResult = result
                    } label: {
                        PerformanceResultCard(result: result)
                    }
                    .buttonStyle(.pressable(scale: 0.98))
                }
            }
            .padding(EdgeInsets(top: 16, leading: 16, bottom: 24, trailing: 16))
        }
        .refreshable {
            async let results: Void = viewModel.fetchResults()
            async let count: Void = viewModel.fetchPendingCount()
            _ = await (results, count)
        }
    }

    private func skeleton(@ViewBuilder card: () -> some View) -> some View {
        let placeholder = card()
        return ScrollView {
            VStack(spacing: 12) {
                ForEach(0..<3, id: \.self) { _ in
                    placeholder
                        .redacted(reason: .placeholder)
                }
            }
            .padding(EdgeInsets(top: 16, leading: 16, bottom: 24, trailing: 16))
        }
        .scrollDisabled(true)
        .accessibilityLabel(L10n.Common.loading)
    }

    private func emptyState(
        icon: String,
        title: String,
        message: String,
        refresh: @escaping () async -> Void
    ) -> some View {
        ScrollView {
            EmptyStateView(
                icon: icon,
                color: AppColors.quickPerformance,
                title: title,
                message: message
            )
            .padding(.top, 100)
        }
        .refreshable {
            await refresh()
        }
    }
}

#if DEBUG
#Preview("Tasks") {
    NavigationStack {
        PerformanceScreen(autoLoad: false)
    }
    .environment(PerformanceViewModel.preview())
}

#Preview("Results") {
    NavigationStack {
        PerformanceScreen(initialTab: .results, autoLoad: false)
    }
    .environment(PerformanceViewModel.preview())
}

#Preview("Empty") {
    NavigationStack {
        PerformanceScreen(autoLoad: false)
    }
    .environment(PerformanceViewModel.preview(tasks: [], results: [], pendingCount: 0))
}
#endif
