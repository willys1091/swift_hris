import SwiftUI

struct PerformanceFormScreen: View {
    private enum CommentField: Hashable {
        case behavior
        case kpi
    }

    private static let maxCommentLength = 5000
    private static let anonymousPeers = 3

    let taskId: Int

    @Environment(PerformanceViewModel.self) private var viewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

    @State private var detail: PerformanceTaskDetail?
    @State private var scores: [String: Int]
    @State private var behaviorComment: String
    @State private var kpiComment: String
    @State private var loadError: String?
    @State private var showMissing = false
    @State private var scrollTarget: String?
    @State private var lastJump: String?
    @State private var flashCode: String?
    @State private var confirmSubmit = false
    @State private var showSuccess = false
    @State private var successMessage = ""
    @State private var snackbarMessage = ""
    @State private var snackbarType = SnackbarType.error
    @State private var showSnackbar = false
    @State private var showDiscard = false
    @State private var showDetails = false
    @State private var showGuide = false
    @State private var discarded = false
    @State private var autosaver: PerformanceAutosaver
    @FocusState private var focusedField: CommentField?

    init(taskId: Int, initialDetail: PerformanceTaskDetail? = nil, autosaveDelay: Duration = .seconds(5)) {
        self.taskId = taskId
        _detail = State(initialValue: initialDetail)
        _scores = State(initialValue: initialDetail?.scores ?? [:])
        _behaviorComment = State(initialValue: initialDetail?.behavior.comment ?? "")
        _kpiComment = State(initialValue: initialDetail?.kpi?.comment ?? "")
        let autosaver = PerformanceAutosaver(delay: autosaveDelay)
        if let initialDetail {
            autosaver.reset(to: PerformanceFormDraft(detail: initialDetail))
        }
        _autosaver = State(initialValue: autosaver)
    }

    var body: some View {
        ZStack {
            content
            if viewModel.isSaving {
                ProgressView()
                    .controlSize(.large)
                    .tint(AppColors.primaryText)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.ultraThinMaterial)
            }
        }
        .background(AppColors.background)
        .navigationTitle(L10n.Performance.formTitle)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton(isBlocked: isDirty) {
            focusedField = nil
            showDiscard = true
        }
        .safeAreaInset(edge: .bottom) {
            if let detail, detail.task.canEdit {
                actionBar(detail)
            }
        }
        .alert(L10n.Performance.submitConfirmTitle, isPresented: $confirmSubmit) {
            Button(L10n.Common.cancel, role: .cancel) {}
            Button(L10n.Performance.submit) {
                Task { await submit() }
            }
        } message: {
            Text(L10n.Performance.submitConfirmMessage)
        }
        .alert(L10n.Performance.discardTitle, isPresented: $showDiscard) {
            Button(L10n.Common.cancel, role: .cancel) {}
            Button(L10n.Performance.discard, role: .destructive) {
                discarded = true
                autosaver.cancel()
                dismiss()
            }
        } message: {
            Text(L10n.Performance.discardMessage)
        }
        .successDialog(
            isPresented: $showSuccess,
            title: L10n.Performance.submitSuccessTitle,
            message: successMessage,
            onPressed: { dismiss() }
        )
        .customSnackbar(message: snackbarMessage, type: snackbarType, isPresented: $showSnackbar)
        .onChange(of: currentDraft) { _, draft in
            guard detail?.task.canEdit == true else { return }
            autosaver.schedule(draft)
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .background, isDirty else { return }
            let draft = currentDraft
            Task { await autosaver.flush(draft) }
        }
        .onDisappear {
            guard !discarded, isDirty else { return }
            let draft = currentDraft
            let saver = autosaver
            Task { await saver.flush(draft) }
        }
        .task {
            autosaver.perform = { draft in await autosave(draft) }
            guard detail == nil else { return }
            await load()
        }
    }

    private var currentDraft: PerformanceFormDraft {
        PerformanceFormDraft(scores: scores, behaviorComment: behaviorComment, kpiComment: kpiComment)
    }

    private var isDirty: Bool {
        guard let detail, detail.task.canEdit else { return false }
        return autosaver.isDirty(currentDraft)
    }

    @ViewBuilder
    private var content: some View {
        if let detail {
            form(detail)
        } else if let loadError {
            PerformanceErrorState(message: loadError) {
                await reload()
            }
        } else {
            ProgressView()
                .controlSize(.large)
                .tint(AppColors.primaryText)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func form(_ detail: PerformanceTaskDetail) -> some View {
        let isAnonymous = Self.isAnonymousRole(detail.task.role)
        return ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    headerCard(detail)
                    if !detail.task.canEdit {
                        readOnlyBanner(detail)
                    }
                    if isAnonymous {
                        anonymityBox
                    }
                    scaleLegend
                    if detail.task.canEdit {
                        fillGuide
                    } else {
                        Text(L10n.Performance.Guide.pYourAnswers)
                            .appFont(13, weight: .bold)
                            .foregroundStyle(AppColors.textBody)
                            .accessibilityAddTraits(.isHeader)
                    }
                    sectionTitle(
                        L10n.Performance.behaviorSection,
                        icon: "person.fill.checkmark",
                        hint: L10n.Performance.Tip.eSecBhv
                    )
                    ForEach(detail.behavior.competencies) { competency in
                        competencyCard(competency, detail: detail)
                    }
                    commentSection(
                        L10n.Performance.behaviorComment,
                        hint: isAnonymous ? L10n.Performance.Tip.eCmtBhvPeer : L10n.Performance.Tip.eCmtBhv,
                        text: $behaviorComment,
                        field: .behavior,
                        canEdit: detail.task.canEdit
                    )
                    if detail.showsKpi, let kpi = detail.kpi {
                        sectionTitle(L10n.Performance.kpiSection, icon: "target", hint: L10n.Performance.Tip.eSecKpi)
                        kpiCard(kpi, detail: detail)
                        commentSection(
                            L10n.Performance.kpiComment,
                            hint: L10n.Performance.Tip.eCmtKpi,
                            text: $kpiComment,
                            field: .kpi,
                            canEdit: detail.task.canEdit
                        )
                    }
                }
                .padding(16)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: scrollTarget) { _, target in
                guard let target else { return }
                withAnimation(.easeInOut(duration: 0.3)) {
                    proxy.scrollTo(target, anchor: .top)
                }
                scrollTarget = nil
            }
        }
    }

    static func isAnonymousRole(_ role: String) -> Bool {
        role == "peer" || role == "subordinate"
    }

    static func roleSentence(_ task: PerformanceTask) -> String {
        let name = task.reviewee?.name.nonBlank ?? "-"
        switch task.role {
        case "self": return L10n.Performance.Guide.pRoleSenSelf
        case "superior": return L10n.Performance.Guide.pRoleSenSup(name: name)
        case "peer": return L10n.Performance.Guide.pRoleSenPeer(name: name)
        case "subordinate": return L10n.Performance.Guide.pRoleSenSub(name: name)
        default: return L10n.Performance.role(task.role, fallback: task.roleLabel)
        }
    }

    private func headerCard(_ detail: PerformanceTaskDetail) -> some View {
        let task = detail.task
        return CustomCard(borderRadius: 16) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 12) {
                    PerformanceAvatar(name: task.reviewee?.name ?? "", photo: task.reviewee?.photo, size: 44)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(task.reviewee?.name ?? "-")
                            .appFont(17, weight: .bold)
                            .foregroundStyle(AppColors.textTitle)
                        let subtitle = PerformanceStyle.subtitle(task.reviewee?.designation, task.reviewee?.department)
                        if !subtitle.isEmpty {
                            Text(subtitle)
                                .appFont(12)
                                .foregroundStyle(AppColors.textBody)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    PerformanceStatusBadge(status: task.status, fallback: task.statusLabel, compact: true)
                }
                HStack(alignment: .center, spacing: 2) {
                    Text(Self.roleSentence(task))
                        .appFont(13, weight: .medium)
                        .foregroundStyle(AppColors.textTitle)
                        .fixedSize(horizontal: false, vertical: true)
                    if let tip = PerformanceRoleChip.tip(task.role) {
                        InfoHint(title: L10n.Performance.role(task.role, fallback: task.roleLabel), message: tip)
                    }
                    Spacer(minLength: 0)
                }
                deadlineLine(task)
                DisclosureGroup(isExpanded: $showDetails) {
                    VStack(alignment: .leading, spacing: 10) {
                        detailRows(detail)
                    }
                    .padding(.top, 8)
                } label: {
                    Text(L10n.Performance.Guide.pDetails)
                        .appFont(13, weight: .semibold)
                        .foregroundStyle(AppColors.primaryText)
                }
                .tint(AppColors.primaryText)
            }
            .padding(16)
        }
    }

    @ViewBuilder
    private func deadlineLine(_ task: PerformanceTask) -> some View {
        if task.isSubmitted, let submittedAt = task.submittedAt {
            Label(L10n.Performance.submittedOn(DateFormatters.withTime(submittedAt)), systemImage: "checkmark.circle")
                .appFont(12)
                .foregroundStyle(AppStatus.approved)
        } else if let due = PerformanceStyle.dueText(task.cycle?.reviewEnd) {
            let isNear = task.canEdit && PerformanceStyle.isDeadlineNear(task.cycle?.reviewEnd)
            InfoHint(title: L10n.Performance.deadline, message: L10n.Performance.Tip.eDeadline) {
                Label(due, systemImage: "calendar")
                    .appFont(12, weight: isNear ? .semibold : .regular)
                    .foregroundStyle(isNear ? AppColors.orange : AppColors.textBody)
                    .accessibilityLabel("\(L10n.Performance.deadline) \(due)")
            }
        }
    }

    @ViewBuilder
    private func detailRows(_ detail: PerformanceTaskDetail) -> some View {
        let task = detail.task
        if let cycle = task.cycle {
            if !cycle.name.isEmpty {
                infoRow(icon: "flag.fill", label: L10n.Performance.cycle, value: cycle.name)
            }
            infoRow(
                icon: "calendar",
                label: L10n.Performance.period,
                value: PerformanceStyle.period(cycle.periodStart, cycle.periodEnd),
                hint: L10n.Performance.Tip.gPeriod
            )
            if cycle.reviewStart != nil || cycle.reviewEnd != nil {
                infoRow(
                    icon: "clock.fill",
                    label: L10n.Performance.deadline,
                    value: PerformanceStyle.period(cycle.reviewStart, cycle.reviewEnd),
                    hint: L10n.Performance.Tip.gWindow
                )
            }
        }
        if let level = task.level, !level.name.isEmpty {
            infoRow(
                icon: "square.stack.3d.up.fill",
                label: L10n.Performance.level,
                value: PerformanceStyle.subtitle(level.code, level.name),
                hint: L10n.Performance.Tip.gLevel
            )
        }
        if let employeeId = task.reviewee?.employeeId, !employeeId.isEmpty {
            infoRow(icon: "person.text.rectangle", label: L10n.Performance.employeeId, value: employeeId)
        }
    }

    private var divider: some View {
        Rectangle()
            .fill(AppColors.grey.opacity(0.15))
            .frame(height: 1)
    }

    private func infoRow(icon: String, label: String, value: String, hint: String? = nil) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .appFont(12)
                .foregroundStyle(AppColors.primaryText)
                .frame(width: 28, height: 28)
                .background(AppColors.primary.opacity(0.1), in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(label)
                    .appFont(11)
                    .foregroundStyle(AppColors.grey)
                Text(value)
                    .appFont(13, weight: .semibold)
                    .foregroundStyle(AppColors.textTitle)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            if let hint {
                InfoHint(title: label, message: hint)
            }
        }
    }

    private func readOnlyBanner(_ detail: PerformanceTaskDetail) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "lock.fill")
                .appFont(14)
            Text(detail.task.isSubmitted ? L10n.Performance.readOnlySubmitted : L10n.Performance.readOnlyClosed)
                .appFont(12, weight: .medium)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .foregroundStyle(detail.task.isSubmitted ? AppStatus.approved : AppColors.orange)
        .padding(12)
        .background(
            (detail.task.isSubmitted ? AppStatus.approved : AppColors.orange).opacity(0.1),
            in: RoundedRectangle(cornerRadius: 12)
        )
    }

    private var anonymityBox: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "eye.slash.fill")
                .appFont(14)
                .foregroundStyle(AppColors.primaryText)
                .padding(.top, 2)
                .accessibilityHidden(true)
            Text(L10n.Performance.Guide.pAnonBox)
                .appFont(12)
                .foregroundStyle(AppColors.textTitle)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            InfoHint(message: L10n.Performance.Tip.gAnon(count: Self.anonymousPeers))
        }
        .padding(12)
        .background(AppColors.primary.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }

    private var scaleLegend: some View {
        HStack(alignment: .center, spacing: 4) {
            Text(L10n.Performance.Tip.gScale)
                .appFont(12)
                .foregroundStyle(AppColors.textBody)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            PerformanceHelpButton(
                title: L10n.Performance.scaleTitle,
                sections: [
                    PerformanceHelpSection(
                        items: [
                            InfoHintItem(text: L10n.Performance.Tip.gScale1),
                            InfoHintItem(text: L10n.Performance.Tip.gScale2),
                            InfoHintItem(text: L10n.Performance.Tip.gScale3),
                            InfoHintItem(text: L10n.Performance.Tip.gScale4)
                        ]
                    )
                ]
            )
        }
        .padding(.leading, 12)
        .padding(.trailing, 4)
        .padding(.vertical, 2)
        .background(AppColors.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 12))
    }

    private var fillGuide: some View {
        DisclosureGroup(isExpanded: $showGuide) {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(
                    Array([L10n.Performance.Guide.hFill1, L10n.Performance.Guide.hFill2, L10n.Performance.Guide.hFill3].enumerated()),
                    id: \.offset
                ) { index, text in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("\(index + 1).")
                            .appFont(12, weight: .bold)
                            .foregroundStyle(AppColors.primaryText)
                        Text(text)
                            .appFont(12)
                            .foregroundStyle(AppColors.textBody)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(.top, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
        } label: {
            Label(L10n.Performance.Guide.hFillTitle, systemImage: "questionmark.circle")
                .appFont(13, weight: .semibold)
                .foregroundStyle(AppColors.primaryText)
        }
        .tint(AppColors.primaryText)
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
    }

    private func sectionTitle(_ title: String, icon: String, hint: String) -> some View {
        HStack(spacing: 2) {
            Label {
                Text(title)
                    .appFont(16, weight: .bold)
                    .foregroundStyle(AppColors.textTitle)
            } icon: {
                Image(systemName: icon)
                    .appFont(15, weight: .semibold)
                    .foregroundStyle(AppColors.primaryText)
            }
            .accessibilityAddTraits(.isHeader)
            InfoHint(title: title, message: hint)
        }
        .padding(.top, 4)
    }

    private func competencyCard(_ competency: PerformanceCompetency, detail: PerformanceTaskDetail) -> some View {
        let codes = competency.indicators.map(\.code)
        let numbers = detail.itemNumbers
        return CustomCard(borderRadius: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .center, spacing: 8) {
                    codeBadge(competency.code)
                    InfoHint(
                        title: PerformanceStyle.subtitle(competency.code, competency.name),
                        message: competency.description ?? L10n.Performance.Tip.eComp
                    ) {
                        Text(competency.name)
                            .appFont(15, weight: .bold)
                            .foregroundStyle(AppColors.textTitle)
                            .multilineTextAlignment(.leading)
                    }
                    Spacer(minLength: 4)
                    InfoHint(message: L10n.Performance.Tip.eCompCount) {
                        completionBadge(codes)
                    }
                }
                ForEach(Array(competency.indicators.enumerated()), id: \.element.id) { index, indicator in
                    if index > 0 {
                        divider
                    }
                    itemRow(
                        code: indicator.code,
                        number: numbers[indicator.code] ?? index + 1,
                        title: indicator.text,
                        description: nil,
                        detail: detail
                    )
                }
            }
            .padding(14)
        }
    }

    private func kpiCard(_ kpi: PerformanceKpiSection, detail: PerformanceTaskDetail) -> some View {
        let numbers = detail.itemNumbers
        return CustomCard(borderRadius: 16) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Spacer(minLength: 0)
                    completionBadge(kpi.items.map(\.code))
                }
                ForEach(Array(kpi.items.enumerated()), id: \.element.id) { index, item in
                    if index > 0 {
                        divider
                    }
                    itemRow(
                        code: item.code,
                        number: numbers[item.code] ?? index + 1,
                        title: PerformanceStyle.kpiName(item.name, item.nameEn),
                        description: item.description,
                        detail: detail
                    )
                }
            }
            .padding(14)
        }
    }

    private func codeBadge(_ code: String) -> some View {
        Text(code)
            .appFont(11, weight: .bold)
            .foregroundStyle(AppColors.primaryText)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(AppColors.primary.opacity(0.1), in: RoundedRectangle(cornerRadius: 6))
    }

    private func completionBadge(_ codes: [String]) -> some View {
        let answered = codes.filter { scores[$0] != nil }.count
        let isComplete = !codes.isEmpty && answered == codes.count
        return HStack(spacing: 4) {
            if isComplete {
                Image(systemName: "checkmark.circle.fill")
            }
            Text(L10n.Performance.progressShort(answered, codes.count))
                .monospacedDigit()
        }
        .appFont(11, weight: .semibold)
        .foregroundStyle(isComplete ? AppStatus.approved : AppColors.grey)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(L10n.Performance.progressCount(answered, codes.count))
    }

    private func itemRow(
        code: String,
        number: Int,
        title: String,
        description: String?,
        detail: PerformanceTaskDetail
    ) -> some View {
        let isMissing = showMissing && scores[code] == nil
        let isFlashing = flashCode == code
        let highlight: Color = isFlashing ? AppColors.orange.opacity(0.16) : (isMissing ? AppColors.red.opacity(0.06) : .clear)
        return VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("\(number).")
                    .appFont(13, weight: .semibold)
                    .monospacedDigit()
                    .foregroundStyle(AppColors.grey)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .appFont(13, weight: .medium)
                        .foregroundStyle(AppColors.textTitle)
                        .fixedSize(horizontal: false, vertical: true)
                    if let description, !description.isEmpty {
                        Text(description)
                            .appFont(11)
                            .foregroundStyle(AppColors.textBody)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            ScoreSelector(
                value: scores[code],
                options: detail.scaleOptions,
                isEnabled: detail.task.canEdit && !viewModel.isSaving,
                isMissing: isMissing || isFlashing
            ) { value in
                scores[code] = value
            }
        }
        .padding(8)
        .background(highlight, in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(AppColors.orange.opacity(isFlashing ? 0.6 : 0), lineWidth: 1.5)
        )
        .animation(.easeInOut(duration: 0.3), value: isFlashing)
        .id(code)
    }

    private func commentSection(
        _ title: String,
        hint: String,
        text: Binding<String>,
        field: CommentField,
        canEdit: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            InfoHint(title: title, message: hint) {
                CustomLabel(label: title)
            }
            if canEdit {
                TextField(L10n.Performance.commentPlaceholder, text: text, axis: .vertical)
                    .focused($focusedField, equals: field)
                    .appFont(14)
                    .lineLimit(3...8)
                    .padding(12)
                    .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppColors.grey.opacity(0.3)))
                    .disabled(viewModel.isSaving)
                    .onChange(of: text.wrappedValue) { _, value in
                        if PerformanceStyle.textLength(value) > Self.maxCommentLength {
                            text.wrappedValue = PerformanceStyle.truncated(value, limit: Self.maxCommentLength)
                        }
                    }
                let length = PerformanceStyle.textLength(text.wrappedValue)
                if length > Self.maxCommentLength - 500 {
                    Text("\(length)/\(Self.maxCommentLength)")
                        .appFont(10)
                        .monospacedDigit()
                        .foregroundStyle(AppColors.grey)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }
            } else {
                let value = text.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines)
                Text(value.isEmpty ? L10n.Performance.noComment : value)
                    .appFont(14)
                    .foregroundStyle(value.isEmpty ? AppColors.grey : AppColors.textTitle)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(.top, 4)
    }

    private func actionBar(_ detail: PerformanceTaskDetail) -> some View {
        let codes = detail.requiredCodes
        let answered = codes.filter { scores[$0] != nil }.count
        let left = codes.count - answered
        let isComplete = !codes.isEmpty && left == 0
        return VStack(spacing: 8) {
            HStack(spacing: 4) {
                Button {
                    jumpToMissing(detail, from: nil)
                } label: {
                    Text(progressText(answered: answered, total: codes.count, left: left))
                        .appFont(12, weight: .semibold)
                        .monospacedDigit()
                        .foregroundStyle(AppColors.textTitle)
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                }
                .buttonStyle(.plain)
                InfoHint(
                    title: L10n.Performance.progressCount(answered, codes.count),
                    message: L10n.Performance.Tip.eBar,
                    items: [
                        InfoHintItem(label: L10n.Performance.saveDraft, text: L10n.Performance.Tip.eSaveDraft),
                        InfoHintItem(label: L10n.Performance.submit, text: L10n.Performance.Tip.eSend)
                    ]
                )
                Spacer(minLength: 4)
                if isComplete {
                    Image(systemName: "checkmark.circle.fill")
                        .appFont(16)
                        .foregroundStyle(AppStatus.approved)
                        .frame(minHeight: 32)
                } else {
                    Button {
                        jumpToMissing(detail, from: lastJump)
                    } label: {
                        Label(L10n.Performance.Guide.pNextEmpty, systemImage: "arrow.down.circle")
                            .appFont(12, weight: .bold)
                            .foregroundStyle(AppColors.primaryText)
                            .padding(.horizontal, 10)
                            .frame(minHeight: 32)
                            .background(AppColors.primary.opacity(0.1), in: Capsule())
                    }
                    .buttonStyle(.pressable)
                }
            }
            HStack(spacing: 8) {
                ProgressView(value: Double(answered), total: Double(max(codes.count, 1)))
                    .tint(isComplete ? AppStatus.approved : AppColors.primary)
                autosaveStatus
            }
            HStack(spacing: 12) {
                draftButton
                CustomButton(
                    label: L10n.Performance.submit,
                    action: viewModel.isSaving ? nil : { attemptSubmit(detail) },
                    isLoading: viewModel.isSaving
                )
                .accessibilityHint(L10n.Performance.Tip.eSend)
            }
        }
        .padding(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
        .background {
            AppColors.surface
                .ignoresSafeArea(edges: [.bottom, .horizontal])
                .shadow(color: .black.opacity(0.06), radius: 8, y: -2)
        }
    }

    private func progressText(answered: Int, total: Int, left: Int) -> String {
        let progress = L10n.Performance.progressCount(answered, total)
        guard left > 0 else { return progress }
        return "\(progress) · \(L10n.Performance.Guide.pLeft(count: left))"
    }

    @ViewBuilder
    private var autosaveStatus: some View {
        switch autosaver.state {
        case .idle:
            EmptyView()
        case .saving:
            ProgressView()
                .controlSize(.mini)
        case .saved(let date):
            Label(L10n.Performance.Guide.pAutosaved(time: PerformanceStyle.clockTime(date)), systemImage: "checkmark.icloud")
                .appFont(10)
                .foregroundStyle(AppColors.grey)
                .lineLimit(1)
                .fixedSize()
        case .failed:
            InfoHint(message: L10n.Performance.Guide.pAutosaveFail) {
                Label(L10n.Performance.Guide.pAutosaveFail, systemImage: "exclamationmark.icloud")
                    .appFont(10, weight: .semibold)
                    .foregroundStyle(AppColors.orange)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .frame(maxWidth: 200)
        }
    }

    private var draftButton: some View {
        Button {
            focusedField = nil
            Task { await saveDraft() }
        } label: {
            Text(L10n.Performance.saveDraft)
                .font(AppTextStyles.button)
                .foregroundStyle(AppColors.primaryText)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(AppColors.surface, in: RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(AppColors.primaryText, lineWidth: 1.5))
        }
        .buttonStyle(.pressable)
        .disabled(viewModel.isSaving)
        .accessibilityHint(L10n.Performance.Tip.eSaveDraft)
    }

    private func jumpToMissing(_ detail: PerformanceTaskDetail, from code: String?) {
        guard let target = detail.nextMissing(after: code, in: scores) else { return }
        focusedField = nil
        lastJump = target
        scrollTarget = target
        flashCode = target
        Task {
            try? await Task.sleep(for: .seconds(1.5))
            if flashCode == target {
                flashCode = nil
            }
        }
    }

    private func attemptSubmit(_ detail: PerformanceTaskDetail) {
        focusedField = nil
        let missing = detail.missingCodes(in: scores)
        guard missing.isEmpty else {
            showMissing = true
            Haptics.warning()
            showToast(L10n.Performance.missingAnswers(missing.count))
            jumpToMissing(detail, from: nil)
            return
        }
        confirmSubmit = true
    }

    private func payload(_ draft: PerformanceFormDraft, detail: PerformanceTaskDetail) -> (scores: [String: Int], behavior: String, kpi: String?) {
        let allowed = Set(detail.requiredCodes)
        return (
            draft.scores.filter { allowed.contains($0.key) },
            draft.behaviorComment.trimmingCharacters(in: .whitespacesAndNewlines),
            detail.task.hasKpi ? draft.kpiComment.trimmingCharacters(in: .whitespacesAndNewlines) : nil
        )
    }

    private func autosave(_ draft: PerformanceFormDraft) async -> Bool {
        guard let detail, detail.task.canEdit, !viewModel.isSaving else { return false }
        let body = payload(draft, detail: detail)
        let outcome = await viewModel.autosaveTask(
            id: taskId,
            scores: body.scores,
            behaviorComment: body.behavior,
            kpiComment: body.kpi
        )
        switch outcome {
        case .saved(let updated):
            if let updated {
                self.detail = updated
            }
            return true
        case .rejected(let message):
            showToast(message)
            if let fresh = await viewModel.fetchTask(id: taskId), !fresh.task.canEdit {
                apply(fresh)
            }
            return false
        case .failed:
            return false
        }
    }

    private func saveDraft() async {
        guard let detail else { return }
        focusedField = nil
        await autosaver.suspend()
        defer { autosaver.resume() }
        let draft = currentDraft
        let body = payload(draft, detail: detail)
        let outcome = await viewModel.saveTask(
            id: taskId,
            submit: false,
            scores: body.scores,
            behaviorComment: body.behavior,
            kpiComment: body.kpi
        )
        guard outcome.success else {
            await handleSaveFailure()
            return
        }
        Haptics.success()
        if let updated = outcome.detail {
            self.detail = updated
        }
        autosaver.markSaved(draft)
        showToast(draftSavedMessage(detail: self.detail ?? detail, draft: draft), type: .success)
    }

    private func draftSavedMessage(detail: PerformanceTaskDetail, draft: PerformanceFormDraft) -> String {
        guard let reviewEnd = detail.task.cycle?.reviewEnd, !reviewEnd.isEmpty else {
            return L10n.Performance.draftSaved
        }
        let codes = detail.requiredCodes
        return L10n.Performance.Guide.pDraftSaved(
            answered: codes.filter { draft.scores[$0] != nil }.count,
            total: codes.count,
            date: DateFormatters.simple(reviewEnd)
        )
    }

    private func submit() async {
        guard let detail else { return }
        focusedField = nil
        await autosaver.suspend()
        let body = payload(currentDraft, detail: detail)
        let outcome = await viewModel.saveTask(
            id: taskId,
            submit: true,
            scores: body.scores,
            behaviorComment: body.behavior,
            kpiComment: body.kpi
        )
        guard outcome.success else {
            autosaver.resume()
            await handleSaveFailure()
            return
        }
        Haptics.success()
        if let updated = outcome.detail {
            apply(updated)
        } else if let fresh = await viewModel.fetchTask(id: taskId) {
            apply(fresh)
        }
        showMissing = false
        await viewModel.refreshPendingCount()
        successMessage = Self.sentMessage(task: detail.task, pending: viewModel.pendingCount)
        showSuccess = true
    }

    static func sentMessage(task: PerformanceTask, pending: Int) -> String {
        var parts = [L10n.Performance.submitSuccessMessage]
        if task.role == "self" {
            parts.append(L10n.Performance.Guide.pSentSelf)
        } else if let reviewEnd = task.cycle?.reviewEnd, !reviewEnd.isEmpty {
            parts.append(L10n.Performance.Guide.pSentOther(date: DateFormatters.simple(reviewEnd)))
        }
        if pending > 0 {
            parts.append(L10n.Performance.Guide.pSentLeft(count: pending))
        }
        return parts.joined(separator: "\n\n")
    }

    private func handleSaveFailure() async {
        Haptics.error()
        showToast(viewModel.errorMessage ?? L10n.Performance.saveFailed)
        if let fresh = await viewModel.fetchTask(id: taskId), !fresh.task.canEdit {
            apply(fresh)
        }
    }

    private func reload() async {
        loadError = nil
        await load()
    }

    private func load() async {
        if let loaded = await viewModel.fetchTask(id: taskId) {
            loadError = nil
            apply(loaded)
        } else if detail == nil {
            loadError = viewModel.errorMessage ?? L10n.Performance.loadFailed
        }
    }

    private func apply(_ updated: PerformanceTaskDetail) {
        autosaver.reset(to: PerformanceFormDraft(detail: updated))
        detail = updated
        scores = updated.scores
        behaviorComment = updated.behavior.comment ?? ""
        kpiComment = updated.kpi?.comment ?? ""
    }

    private func showToast(_ message: String, type: SnackbarType = .error) {
        snackbarMessage = message
        snackbarType = type
        showSnackbar = true
    }
}

#if DEBUG
#Preview("Self review") {
    NavigationStack {
        if let detail = PerformanceSamples.taskDetail {
            PerformanceFormScreen(taskId: detail.id, initialDetail: detail)
        } else {
            PerformanceSampleCheckView()
        }
    }
    .environment(PerformanceViewModel.preview())
}

#Preview("Peer review") {
    NavigationStack {
        if let detail = PerformanceSamples.peerTaskDetail {
            PerformanceFormScreen(taskId: detail.id, initialDetail: detail)
        } else {
            PerformanceSampleCheckView()
        }
    }
    .environment(PerformanceViewModel.preview())
}

#Preview("All answered") {
    NavigationStack {
        if let detail = PerformanceSamples.completeTaskDetail {
            PerformanceFormScreen(taskId: detail.id, initialDetail: detail)
        } else {
            PerformanceSampleCheckView()
        }
    }
    .environment(PerformanceViewModel.preview())
}

#Preview("Subordinate (api-samples/ux)") {
    NavigationStack {
        if let detail = PerformanceSamples.uxSubordinateTask {
            PerformanceFormScreen(taskId: detail.id, initialDetail: detail)
        } else {
            PerformanceSampleCheckView()
        }
    }
    .environment(PerformanceViewModel.preview())
}

#Preview("Read-only") {
    NavigationStack {
        if let detail = PerformanceSamples.submittedTaskDetail {
            PerformanceFormScreen(taskId: detail.id, initialDetail: detail)
        } else {
            PerformanceSampleCheckView()
        }
    }
    .environment(PerformanceViewModel.preview())
}
#endif
