import SwiftUI

struct PerformanceResultScreen: View {
    private static let maxNoteLength = 2000

    let resultId: Int

    @Environment(PerformanceViewModel.self) private var viewModel

    @State private var detail: PerformanceResultDetail?
    @State private var loadError: String?
    @State private var note = ""
    @State private var showConfirm = false
    @State private var showSuccess = false
    @State private var snackbarMessage = ""
    @State private var showSnackbar = false
    @FocusState private var noteFocused: Bool

    init(resultId: Int, initialDetail: PerformanceResultDetail? = nil) {
        self.resultId = resultId
        _detail = State(initialValue: initialDetail)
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
        .navigationTitle(L10n.Performance.resultTitle)
        .navigationBarTitleDisplayMode(.inline)
        .plainBackButton()
        .alert(L10n.Performance.acknowledgeConfirmTitle, isPresented: $showConfirm) {
            Button(L10n.Common.cancel, role: .cancel) {}
            Button(L10n.Performance.acknowledgeConfirm) {
                Task { await acknowledge() }
            }
        } message: {
            Text(L10n.Performance.acknowledgeConfirmMessage + "\n\n" + L10n.Performance.Guide.pAckConfirm)
        }
        .successDialog(
            isPresented: $showSuccess,
            message: L10n.Performance.acknowledgeSuccess
        )
        .customSnackbar(message: snackbarMessage, type: .error, isPresented: $showSnackbar)
        .task {
            guard detail == nil else { return }
            await load()
        }
    }

    @ViewBuilder
    private var content: some View {
        if let detail {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    scoreCard(detail)
                    flagCards(detail)
                    employeeSection(detail)
                    if let summary = detail.summary {
                        raterSection(summary, detail: detail)
                    } else if detail.result.peerHidden {
                        peerHiddenNotice
                    }
                    if !detail.competencies.isEmpty {
                        competencySection(detail)
                    }
                    if !detail.kpis.isEmpty {
                        kpiSection(detail.kpis)
                    }
                    commentSection(detail.comments)
                    if hasDevelopment(detail) {
                        developmentSection(detail)
                    }
                    if detail.result.isAcknowledged || detail.canAcknowledge {
                        acknowledgeSection(detail)
                    }
                }
                .padding(16)
            }
            .scrollDismissesKeyboard(.interactively)
            .refreshable {
                await load()
            }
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

    private func scoreCard(_ detail: PerformanceResultDetail) -> some View {
        let result = detail.result
        let accent = PerformanceStyle.classificationColor(result.classification, hex: result.classificationColor)
        return VStack(spacing: 6) {
            if let cycleName = result.cycle?.name, !cycleName.isEmpty {
                Text(cycleName)
                    .appFont(14, weight: .semibold)
                    .multilineTextAlignment(.center)
            }
            Text(PerformanceStyle.period(result.cycle?.periodStart, result.cycle?.periodEnd))
                .appFont(12)
                .opacity(0.9)
            finalScoreView(detail)
                .padding(.top, 8)
            Text(L10n.Performance.finalScore)
                .appFont(12, weight: .medium)
                .opacity(0.9)
            Text(L10n.Performance.classification(result.classification, fallback: result.classificationLabel))
                .appFont(13, weight: .bold)
                .foregroundStyle(accent)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(AppColors.white, in: Capsule())
                .padding(.top, 6)
            HStack(spacing: 0) {
                scoreMetric(L10n.Performance.behaviorScore, result.behaviorScore)
                Rectangle()
                    .fill(AppColors.white.opacity(0.35))
                    .frame(width: 1, height: 36)
                scoreMetric(L10n.Performance.kpiScore, result.kpiScore)
            }
            .padding(.top, 12)
        }
        .foregroundStyle(AppColors.white)
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                colors: [accent, accent.opacity(0.82)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 20)
        )
        .shadow(color: accent.opacity(0.25), radius: 12, y: 4)
    }

    @ViewBuilder
    private func finalScoreView(_ detail: PerformanceResultDetail) -> some View {
        let score = PerformanceStyle.score(detail.result.finalScore)
        if let scoring = detail.scoring {
            let max = PerformanceStyle.rawScore(scoring.maxScore)
            HStack(alignment: .center, spacing: 2) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(score)
                        .appFont(44, weight: .bold)
                    Text("/ \(max)")
                        .appFont(22, weight: .semibold)
                        .opacity(0.85)
                }
                .monospacedDigit()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(L10n.Performance.Guide.pScoreMax(score: score, max: max))
                PerformanceHelpButton(
                    title: L10n.Performance.Guide.hReadTitle,
                    lead: L10n.Performance.Tip.eFinal(
                        behavior: PerformanceStyle.rawScore(scoring.finalWeight("behavior")),
                        kpi: PerformanceStyle.rawScore(scoring.finalWeight("kpi")),
                        multiplier: PerformanceStyle.rawScore(scoring.multiplier),
                        max: max
                    ),
                    sections: Self.readingSections(detail, scoring: scoring)
                )
            }
        } else {
            Text(score)
                .appFont(44, weight: .bold)
                .monospacedDigit()
        }
    }

    static func readingSections(_ detail: PerformanceResultDetail, scoring: PerformanceScoring) -> [PerformanceHelpSection] {
        func weight(_ value: Double) -> String { PerformanceStyle.rawScore(value) }
        var scoreItems = [
            InfoHintItem(
                label: L10n.Performance.behaviorScore,
                text: L10n.Performance.Tip.gBhvScore(
                    selfWeight: weight(scoring.behaviorWeight("self")),
                    superiorWeight: weight(scoring.behaviorWeight("superior")),
                    peerWeight: weight(scoring.behaviorWeight("peer"))
                )
            ),
            InfoHintItem(
                label: L10n.Performance.kpiScore,
                text: L10n.Performance.Tip.gKpiScore(
                    selfWeight: weight(scoring.kpiWeight("self")),
                    superiorWeight: weight(scoring.kpiWeight("superior"))
                )
            )
        ]
        if scoring.isRebalanced {
            scoreItems.append(InfoHintItem(text: L10n.Performance.rebalanced))
        }
        scoreItems.append(
            InfoHintItem(
                label: L10n.Performance.finalScore,
                text: L10n.Performance.Tip.gFinal(
                    behavior: weight(scoring.finalWeight("behavior")),
                    kpi: weight(scoring.finalWeight("kpi")),
                    multiplier: weight(scoring.multiplier),
                    max: weight(scoring.maxScore)
                )
            )
        )
        var sections = [PerformanceHelpSection(items: scoreItems)]
        if let thresholds = scoring.thresholds {
            let own = detail.result.classification
            let texts = classTexts(thresholds)
            let items = texts.enumerated().map { index, text in
                let isOwn = own == index + 1
                return InfoHintItem(label: isOwn ? L10n.Performance.Guide.hReadYours : nil, text: text, highlight: isOwn)
            }
            sections.append(PerformanceHelpSection(title: L10n.Performance.Guide.hReadClasses, items: items))
        }
        if let final = detail.result.finalScore {
            sections.append(
                PerformanceHelpSection(
                    items: [
                        InfoHintItem(
                            label: L10n.Performance.Guide.hReadExact(score: PerformanceStyle.score(final, digits: 4)),
                            text: L10n.Performance.Tip.gExact
                        )
                    ]
                )
            )
        }
        return sections
    }

    static func classTexts(_ thresholds: PerformanceThresholds) -> [String] {
        let value = { (number: Double) in PerformanceStyle.score(number) }
        return [
            L10n.Performance.Tip.gClass1(min: value(thresholds.exceptional)),
            L10n.Performance.Tip.gClass2(min: value(thresholds.exceeds), max: value(thresholds.exceptional)),
            L10n.Performance.Tip.gClass3(min: value(thresholds.meets), max: value(thresholds.exceeds)),
            L10n.Performance.Tip.gClass4(min: value(thresholds.improvement), max: value(thresholds.meets)),
            L10n.Performance.Tip.gClass5(max: value(thresholds.improvement))
        ]
    }

    @ViewBuilder
    private func flagCards(_ detail: PerformanceResultDetail) -> some View {
        let messages = Self.flagMessages(detail)
        if !messages.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                ForEach(messages, id: \.self) { message in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .appFont(14)
                            .accessibilityHidden(true)
                        Text(message)
                            .appFont(12, weight: .medium)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
            .foregroundStyle(AppColors.orange)
            .padding(12)
            .background(AppColors.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppColors.orange.opacity(0.35)))
        }
    }

    static func flagMessages(_ detail: PerformanceResultDetail) -> [String] {
        var messages: [String] = []
        if detail.selfMissing {
            let renormalize = detail.scoring?.isRenormalize ?? false
            messages.append(renormalize ? L10n.Performance.Guide.pSelfMissingRn : L10n.Performance.Guide.pSelfMissing)
        }
        if detail.superiorMissing {
            messages.append(L10n.Performance.Guide.pSupMissing)
        }
        return messages
    }

    private func scoreMetric(_ label: String, _ value: Double?) -> some View {
        VStack(spacing: 2) {
            Text(PerformanceStyle.score(value))
                .appFont(20, weight: .bold)
                .monospacedDigit()
            Text(label)
                .appFont(11)
                .opacity(0.9)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    private func employeeSection(_ detail: PerformanceResultDetail) -> some View {
        PerformanceSection(L10n.Performance.employeeSection, icon: "person.text.rectangle") {
            VStack(alignment: .leading, spacing: 10) {
                if let employee = detail.employee {
                    Text(employee.name)
                        .appFont(16, weight: .bold)
                        .foregroundStyle(AppColors.textTitle)
                    infoLine(L10n.Performance.employeeId, employee.employeeId)
                    infoLine(L10n.Performance.department, employee.department)
                    infoLine(L10n.Performance.designation, employee.designation)
                    if let joinDate = employee.joinDate, !joinDate.isEmpty {
                        infoLine(L10n.Performance.joinDate, DateFormatters.simple(joinDate))
                    }
                }
                if let level = detail.result.level, !level.name.isEmpty {
                    infoLine(L10n.Performance.level, PerformanceStyle.subtitle(level.code, level.name))
                }
                infoLine(L10n.Performance.superior, detail.superiorName)
            }
        }
    }

    @ViewBuilder
    private func infoLine(_ label: String, _ value: String?) -> some View {
        if let value, !value.isEmpty {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(label)
                    .appFont(12)
                    .foregroundStyle(AppColors.grey)
                Spacer(minLength: 8)
                Text(value)
                    .appFont(13, weight: .semibold)
                    .foregroundStyle(AppColors.textTitle)
                    .multilineTextAlignment(.trailing)
            }
            .accessibilityElement(children: .combine)
        }
    }

    private enum PeerState {
        case visible
        case hidden
        case none
    }

    private func peerState(_ detail: PerformanceResultDetail) -> PeerState {
        if detail.result.peerHidden { return .hidden }
        if (detail.summary?.peerCount ?? 0) == 0 { return .none }
        return .visible
    }

    private func peerHiddenTip(_ detail: PerformanceResultDetail) -> String {
        L10n.Performance.Tip.ePeerHidden(count: detail.scoring?.minAnonymousPeers ?? 3)
    }

    private func peerHeader(_ detail: PerformanceResultDetail) -> some View {
        let state = peerState(detail)
        let title = state == .visible
            ? L10n.Performance.peerCount(detail.summary?.peerCount ?? 0)
            : L10n.Performance.peerColumn
        let tip: String = switch state {
        case .visible: L10n.Performance.Tip.eColPeer
        case .hidden: peerHiddenTip(detail)
        case .none: L10n.Performance.Tip.ePeerNone
        }
        return InfoHint(title: L10n.Performance.peerColumn, message: tip) {
            columnHeader(title)
        }
    }

    private func raterSection(_ summary: PerformanceResultSummary, detail: PerformanceResultDetail) -> some View {
        PerformanceSection(L10n.Performance.raterSection, icon: "person.3.fill", hint: L10n.Performance.Tip.g360) {
            VStack(alignment: .leading, spacing: 14) {
                Grid(alignment: .trailing, horizontalSpacing: 6, verticalSpacing: 6) {
                    GridRow {
                        Text("")
                            .gridColumnAlignment(.leading)
                        InfoHint(title: L10n.Performance.selfColumn, message: L10n.Performance.Tip.eColSelf) {
                            columnHeader(L10n.Performance.selfColumn)
                        }
                        InfoHint(title: L10n.Performance.superiorColumn, message: L10n.Performance.Tip.eColSup) {
                            columnHeader(L10n.Performance.superiorColumn)
                        }
                        peerHeader(detail)
                    }
                    tableDivider
                    GridRow {
                        hintedRowLabel(L10n.Performance.behaviorScore, hint: L10n.Performance.Tip.gBehavior)
                        scoreCell(PerformanceStyle.score(summary.behaviorSelf))
                        scoreCell(PerformanceStyle.score(summary.behaviorSuperior))
                        behaviorPeerCell(summary, detail: detail)
                    }
                    GridRow {
                        hintedRowLabel(L10n.Performance.kpiScore, hint: L10n.Performance.Tip.gKpi)
                        scoreCell(PerformanceStyle.score(summary.kpiSelf))
                        scoreCell(PerformanceStyle.score(summary.kpiSuperior))
                        InfoHint(message: L10n.Performance.Tip.ePeerNa) {
                            scoreCell("-")
                        }
                    }
                }
                if detail.result.peerHidden {
                    peerHiddenNotice
                }
            }
        }
    }

    @ViewBuilder
    private func behaviorPeerCell(_ summary: PerformanceResultSummary, detail: PerformanceResultDetail) -> some View {
        switch peerState(detail) {
        case .hidden:
            InfoHint(message: peerHiddenTip(detail)) {
                lockCell
            }
        case .none:
            InfoHint(message: L10n.Performance.Tip.ePeerNone) {
                scoreCell("-")
            }
        case .visible:
            scoreCell(PerformanceStyle.score(summary.behaviorPeer))
        }
    }

    private var lockCell: some View {
        Image(systemName: "lock.fill")
            .appFont(12)
            .foregroundStyle(AppColors.grey)
            .accessibilityLabel(L10n.Performance.peerHiddenNotice)
    }

    private var peerHiddenNotice: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "eye.slash.fill")
                .appFont(14)
                .foregroundStyle(AppColors.grey)
                .accessibilityHidden(true)
            Text(L10n.Performance.peerHiddenNotice)
                .appFont(12, weight: .medium)
                .foregroundStyle(AppColors.textBody)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(AppColors.grey.opacity(0.1), in: RoundedRectangle(cornerRadius: 12))
    }

    private func competencySection(_ detail: PerformanceResultDetail) -> some View {
        let peerHidden = peerState(detail) == .hidden
        return PerformanceSection(L10n.Performance.competencySection, icon: "person.fill.checkmark", hint: L10n.Performance.Tip.gScale) {
            Grid(alignment: .trailing, horizontalSpacing: 8, verticalSpacing: 8) {
                GridRow {
                    columnHeader(L10n.Performance.competencyColumn)
                        .gridColumnAlignment(.leading)
                    columnHeader(L10n.Performance.selfColumn)
                    columnHeader(L10n.Performance.superiorColumn)
                    peerHeader(detail)
                }
                tableDivider
                ForEach(detail.competencies) { competency in
                    GridRow {
                        competencyName(competency)
                        scoreCell(PerformanceStyle.score(competency.selfScore))
                        scoreCell(PerformanceStyle.score(competency.superiorScore))
                        if peerHidden {
                            lockCell
                        } else {
                            scoreCell(PerformanceStyle.score(competency.peerScore))
                        }
                    }
                }
            }
        }
    }

    private func competencyName(_ competency: PerformanceCompetencyScore) -> some View {
        var items: [InfoHintItem] = []
        if let weight = competency.weight {
            items.append(
                InfoHintItem(
                    label: L10n.Performance.weight(PerformanceStyle.rawScore(weight)),
                    text: L10n.Performance.Tip.gWeightComp
                )
            )
        }
        return InfoHint(
            title: PerformanceStyle.subtitle(competency.code, competency.name),
            message: competency.description ?? L10n.Performance.Tip.eComp,
            items: items
        ) {
            VStack(alignment: .leading, spacing: 2) {
                Text(competency.name)
                    .appFont(13, weight: .semibold)
                    .foregroundStyle(AppColors.textTitle)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(competencyCaption(competency))
                    .appFont(10)
                    .foregroundStyle(AppColors.grey)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func competencyCaption(_ competency: PerformanceCompetencyScore) -> String {
        guard let weight = competency.weight else { return competency.code }
        return "\(competency.code) • \(L10n.Performance.weight(PerformanceStyle.rawScore(weight)))"
    }

    private func kpiSection(_ kpis: [PerformanceKpiScore]) -> some View {
        PerformanceSection(L10n.Performance.kpiScoreSection, icon: "target") {
            Grid(alignment: .trailing, horizontalSpacing: 12, verticalSpacing: 10) {
                GridRow {
                    columnHeader(L10n.Performance.kpiColumn)
                        .gridColumnAlignment(.leading)
                    columnHeader(L10n.Performance.selfColumn)
                    columnHeader(L10n.Performance.superiorColumn)
                }
                tableDivider
                ForEach(kpis) { kpi in
                    GridRow {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(PerformanceStyle.kpiName(kpi.name, kpi.nameEn))
                                .appFont(13, weight: .semibold)
                                .foregroundStyle(AppColors.textTitle)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(kpi.code)
                                .appFont(10)
                                .foregroundStyle(AppColors.grey)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        scoreCell(PerformanceStyle.rawScore(kpi.selfScore))
                        scoreCell(PerformanceStyle.rawScore(kpi.superiorScore))
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private var tableDivider: some View {
        Rectangle()
            .fill(AppColors.grey.opacity(0.15))
            .frame(height: 1)
            .gridCellUnsizedAxes(.horizontal)
    }

    private func columnHeader(_ text: String) -> some View {
        Text(text)
            .appFont(11, weight: .semibold)
            .foregroundStyle(AppColors.grey)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
    }

    private func hintedRowLabel(_ text: String, hint: String) -> some View {
        InfoHint(title: text, message: hint) {
            Text(text)
                .appFont(13, weight: .semibold)
                .foregroundStyle(AppColors.textTitle)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func scoreCell(_ text: String) -> some View {
        Text(text)
            .appFont(13, weight: .medium)
            .monospacedDigit()
            .foregroundStyle(text == "-" ? AppColors.grey : AppColors.textTitle)
    }

    private func commentSection(_ comments: PerformanceResultComments) -> some View {
        PerformanceSection(L10n.Performance.commentSection, icon: "text.bubble.fill") {
            if comments.isEmpty {
                Text(L10n.Performance.noComment)
                    .appFont(13)
                    .foregroundStyle(AppColors.grey)
            } else {
                VStack(alignment: .leading, spacing: 16) {
                    commentGroup(
                        L10n.Performance.yourComments,
                        behavior: comments.selfBehavior,
                        kpi: comments.selfKpi
                    )
                    commentGroup(
                        L10n.Performance.superiorComments,
                        behavior: comments.superiorBehavior,
                        kpi: comments.superiorKpi
                    )
                    if !comments.peers.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            InfoHint(title: L10n.Performance.peerComments, message: L10n.Performance.Tip.ePeerComments) {
                                commentTitle(L10n.Performance.peerComments)
                            }
                            ForEach(Array(comments.peers.enumerated()), id: \.offset) { _, text in
                                commentBubble(nil, text)
                            }
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func commentGroup(_ title: String, behavior: String?, kpi: String?) -> some View {
        let behaviorText = behavior?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let kpiText = kpi?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !behaviorText.isEmpty || !kpiText.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                commentTitle(title)
                if !behaviorText.isEmpty {
                    commentBubble(L10n.Performance.behaviorScore, behaviorText)
                }
                if !kpiText.isEmpty {
                    commentBubble(L10n.Performance.kpiScore, kpiText)
                }
            }
        }
    }

    private func commentTitle(_ text: String) -> some View {
        Text(text)
            .appFont(12, weight: .bold)
            .foregroundStyle(AppColors.textBody)
    }

    private func commentBubble(_ label: String?, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            if let label {
                Text(label)
                    .appFont(10, weight: .semibold)
                    .foregroundStyle(AppColors.primaryText)
            }
            Text(text)
                .appFont(13)
                .foregroundStyle(AppColors.textTitle)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.background, in: RoundedRectangle(cornerRadius: 12))
    }

    private func hasDevelopment(_ detail: PerformanceResultDetail) -> Bool {
        !(detail.developmentPlan ?? "").isEmpty || !(detail.meetingDate ?? "").isEmpty
    }

    private func developmentSection(_ detail: PerformanceResultDetail) -> some View {
        PerformanceSection(
            L10n.Performance.developmentSection,
            icon: "arrow.up.forward.circle.fill",
            hint: L10n.Performance.Tip.eDevplan
        ) {
            VStack(alignment: .leading, spacing: 12) {
                if let meetingDate = detail.meetingDate, !meetingDate.isEmpty {
                    infoLine(L10n.Performance.meetingDate, DateFormatters.full(meetingDate))
                }
                if let plan = detail.developmentPlan, !plan.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        commentTitle(L10n.Performance.developmentPlan)
                        commentBubble(nil, plan)
                    }
                }
            }
        }
    }

    private func acknowledgeSection(_ detail: PerformanceResultDetail) -> some View {
        PerformanceSection(L10n.Performance.acknowledgeSection, icon: "checkmark.seal.fill") {
            if detail.result.isAcknowledged {
                VStack(alignment: .leading, spacing: 10) {
                    Label(
                        L10n.Performance.acknowledgedOn(DateFormatters.withTime(detail.result.acknowledgedAt)),
                        systemImage: "checkmark.circle.fill"
                    )
                    .appFont(13, weight: .semibold)
                    .foregroundStyle(AppStatus.approved)
                    if let ackNote = detail.acknowledgeNote, !ackNote.isEmpty {
                        commentTitle(L10n.Performance.yourNote)
                        commentBubble(nil, ackNote)
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 12) {
                    Text(L10n.Performance.Guide.pAckHelp)
                        .appFont(13)
                        .foregroundStyle(AppColors.textBody)
                        .fixedSize(horizontal: false, vertical: true)
                    InfoHint(title: L10n.Performance.Guide.pAckNoteLbl, message: L10n.Performance.Tip.eAckNote) {
                        Text(L10n.Performance.Guide.pAckNoteLbl)
                            .appFont(12, weight: .semibold)
                            .foregroundStyle(AppColors.textTitle)
                    }
                    TextField(L10n.Performance.commentPlaceholder, text: $note, axis: .vertical)
                        .focused($noteFocused)
                        .appFont(14)
                        .lineLimit(3...6)
                        .padding(12)
                        .background(AppColors.background, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppColors.grey.opacity(0.3)))
                        .disabled(viewModel.isSaving)
                        .onChange(of: note) { _, value in
                            if PerformanceStyle.textLength(value) > Self.maxNoteLength {
                                note = PerformanceStyle.truncated(value, limit: Self.maxNoteLength)
                            }
                        }
                    HStack(spacing: 4) {
                        CustomButton(
                            label: L10n.Performance.acknowledgeButton,
                            action: viewModel.isSaving ? nil : {
                                noteFocused = false
                                showConfirm = true
                            },
                            isLoading: viewModel.isSaving
                        )
                        .accessibilityHint(L10n.Performance.Tip.eAck)
                        InfoHint(title: L10n.Performance.acknowledgeButton, message: L10n.Performance.Tip.eAck)
                    }
                }
            }
        }
    }

    private func acknowledge() async {
        noteFocused = false
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        let outcome = await viewModel.acknowledge(id: resultId, note: trimmed)
        guard outcome.success else {
            Haptics.error()
            snackbarMessage = viewModel.errorMessage ?? L10n.Performance.acknowledgeFailed
            showSnackbar = true
            return
        }
        Haptics.success()
        note = ""
        if let updated = outcome.detail {
            detail = updated
        } else {
            await load()
        }
        showSuccess = true
    }

    private func reload() async {
        loadError = nil
        await load()
    }

    private func load() async {
        if let loaded = await viewModel.fetchResult(id: resultId) {
            loadError = nil
            detail = loaded
        } else if detail == nil {
            loadError = viewModel.errorMessage ?? L10n.Performance.loadFailed
        } else if let message = viewModel.errorMessage {
            snackbarMessage = message
            showSnackbar = true
        }
    }
}

#if DEBUG
#Preview("Result") {
    NavigationStack {
        if let detail = PerformanceSamples.resultDetail {
            PerformanceResultScreen(resultId: detail.id, initialDetail: detail)
        } else {
            PerformanceSampleCheckView()
        }
    }
    .environment(PerformanceViewModel.preview())
}

#Preview("Peers hidden") {
    NavigationStack {
        if let detail = PerformanceSamples.peerHiddenResultDetail {
            PerformanceResultScreen(resultId: detail.id, initialDetail: detail)
        } else {
            PerformanceSampleCheckView()
        }
    }
    .environment(PerformanceViewModel.preview())
}

#Preview("Self missing (api-samples/ux)") {
    NavigationStack {
        if let detail = PerformanceSamples.uxSelfMissingResult {
            PerformanceResultScreen(resultId: detail.id, initialDetail: detail)
        } else {
            PerformanceSampleCheckView()
        }
    }
    .environment(PerformanceViewModel.preview())
}

#Preview("Peers hidden (api-samples/ux)") {
    NavigationStack {
        if let detail = PerformanceSamples.uxPeerHiddenResult {
            PerformanceResultScreen(resultId: detail.id, initialDetail: detail)
        } else {
            PerformanceSampleCheckView()
        }
    }
    .environment(PerformanceViewModel.preview())
}

#Preview("Acknowledged") {
    NavigationStack {
        if let detail = PerformanceSamples.acknowledgedResultDetail {
            PerformanceResultScreen(resultId: detail.id, initialDetail: detail)
        } else {
            PerformanceSampleCheckView()
        }
    }
    .environment(PerformanceViewModel.preview())
}
#endif
