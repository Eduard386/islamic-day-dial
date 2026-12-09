import SwiftUI
import UIKit

private let WATCH_RING_OUTER_DIAMETER_RATIO: CGFloat = 0.6645
private let WATCH_CURRENT_PERIOD_FONT_RATIO: CGFloat = 20 / 420
private let WATCH_HIJRI_COMPACT_FONT_RATIO: CGFloat = 25 / 420
private let WATCH_HIJRI_COMPACT_EMPHASIZED_FONT_RATIO: CGFloat = 26.5 / 420
private let WATCH_HIJRI_COMPACT_EXTRA_EMPHASIZED_FONT_RATIO: CGFloat = 27.5 / 420
private let WATCH_HIJRI_REGULAR_FONT_RATIO: CGFloat = 22 / 420
private let WATCH_HIJRI_YEAR_FONT_RATIO: CGFloat = 19 / 420
/// Amiri is not on the watch. System Arabic still sits small in the hole, so the hole copy grows on its own.
private let WATCH_HOLE_ARABIC_SCALE: CGFloat = 1.5
private let WATCH_METRICS_COMPACT_MIN_SIDE: CGFloat = 176

private func watchHoleScriptScale() -> CGFloat {
    AppLanguage.isRightToLeft ? WATCH_HOLE_ARABIC_SCALE : 1
}
private let WATCH_METRICS_REGULAR_MIN_SIDE: CGFloat = 208

private struct WatchDialMetrics {
    let dialSize: CGFloat
    let sectorTop: CGFloat
    let dateTop: CGFloat
    let centerOffsetY: CGFloat
    let dialVerticalOffset: CGFloat
    let maxTextWidth: CGFloat

    init(containerSize: CGSize) {
        let minSide = min(containerSize.width, containerSize.height)
        let compactness = Self.compactnessFactor(for: minSide)
        let glowPadding = minSide * Self.lerp(0.017, 0.032, compactness)
        let ringOuterDiameter = max(0, minSide - glowPadding * 2)

        dialSize = ringOuterDiameter / WATCH_RING_OUTER_DIAMETER_RATIO

        let holeTop = dialSize * (0.5 - 0.25125)
        let holeHeight = dialSize * 0.5025
        let sectorFactor: CGFloat = AppLanguage.isRightToLeft ? 46 : 55
        let dateFactor: CGFloat = 100
        sectorTop = holeTop + sectorFactor * (holeHeight / 212)
        dateTop = holeTop + dateFactor * (holeHeight / 212)
        centerOffsetY = dialSize * Self.lerp(-10 / 420, -8 / 420, compactness)
        dialVerticalOffset = dialSize * Self.lerp(8 / 420, 10 / 420, compactness)
        maxTextWidth = holeHeight * Self.lerp(0.72, 0.77, compactness)
    }

    private static func compactnessFactor(for minSide: CGFloat) -> CGFloat {
        let clamped = max(WATCH_METRICS_COMPACT_MIN_SIDE, min(WATCH_METRICS_REGULAR_MIN_SIDE, minSide))
        let span = WATCH_METRICS_REGULAR_MIN_SIDE - WATCH_METRICS_COMPACT_MIN_SIDE
        guard span > 0 else { return 0 }
        return 1 - ((clamped - WATCH_METRICS_COMPACT_MIN_SIDE) / span)
    }

    private static func lerp(_ regular: CGFloat, _ compact: CGFloat, _ compactness: CGFloat) -> CGFloat {
        regular + (compact - regular) * compactness
    }
}

struct ContentView: View {
    @StateObject private var mirrorStore = WatchSnapshotStore.shared
    @State private var now = Date()

    private var activeSnapshot: ComputedIslamicDay? {
        mirrorStore.snapshot
    }

    private var effectiveNow: Date {
        if let envelope = mirrorStore.envelope {
            return mirroredWatchRenderNow(envelope: envelope, currentDate: now)
        }
        return now
    }

    var body: some View {
        Group {
            if let snap = activeSnapshot {
                GeometryReader { geo in
                    let metrics = WatchDialMetrics(containerSize: geo.size)
                    ZStack {
                        RingView(
                            snapshot: snap,
                            now: effectiveNow,
                            renderVariant: .phone,
                            observerLocation: mirrorStore.envelope?.location
                        )
                            .frame(width: metrics.dialSize, height: metrics.dialSize)
                            .id(ringRenderIdentity(snapshot: snap, now: effectiveNow, dialSize: metrics.dialSize))
                        ZStack(alignment: .top) {
                            Color.clear
                            currentPeriodView(snapshot: snap, now: effectiveNow, dialSize: metrics.dialSize)
                                .frame(maxWidth: .infinity)
                                .offset(y: metrics.sectorTop)
                            HijriDayMonthLabel(
                                snapshot: snap,
                                now: effectiveNow,
                                dialSize: metrics.dialSize,
                                maxTextWidth: metrics.maxTextWidth
                            )
                                .frame(maxWidth: .infinity)
                                .offset(y: metrics.dateTop)
                            HijriYearLabel(
                                snapshot: snap,
                                now: effectiveNow,
                                isVisible: true,
                                dialSize: metrics.dialSize,
                                maxTextWidth: metrics.maxTextWidth
                            )
                                .frame(maxWidth: .infinity)
                                .offset(y: watchYearTop(snapshot: snap, now: effectiveNow, metrics: metrics))
                            if isAyyamAlBid(snap.hijriDate) {
                                Text(L10n.sectorRing("Ayyam al-Bid"))
                                    .font(.system(size: metrics.dialSize * WATCH_CURRENT_PERIOD_FONT_RATIO * 0.85 * watchHoleScriptScale(), weight: .thin))
                                    .foregroundColor(Colors.neutralHeadingWhite)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.6)
                                    .frame(maxWidth: metrics.maxTextWidth)
                                    .frame(maxWidth: .infinity)
                                    .offset(y: watchAyyamTop(snapshot: snap, now: effectiveNow, metrics: metrics))
                            }
                        }
                        .frame(width: metrics.dialSize, height: metrics.dialSize)
                        .offset(y: metrics.centerOffsetY)
                    }
                    .offset(y: metrics.dialVerticalOffset)
                    .frame(width: geo.size.width, height: geo.size.height)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
            } else {
                VStack(spacing: 10) {
                    ProgressView()
                    Text(L10n.t("waitingSnapshot"))
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Color.white.opacity(0.76))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.ignoresSafeArea())
        .task {
            while !Task.isCancelled {
                now = Date()
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }

    @ViewBuilder
    private func currentPeriodView(snapshot snap: ComputedIslamicDay, now: Date, dialSize: CGFloat) -> some View {
        if shouldSuppressWatchSectorOnEid(snapshot: snap, now: now) {
            Color.clear
                .frame(maxWidth: .infinity)
                .frame(height: dialSize * WATCH_CURRENT_PERIOD_FONT_RATIO * 1.35)
                .allowsHitTesting(false)
        } else {
            let phase = currentPhase(snapshot: snap, now: now)
            Text(L10n.sectorRing(periodLabel(snapshot: snap, now: now)))
                .font(.system(size: dialSize * WATCH_CURRENT_PERIOD_FONT_RATIO * watchHoleScriptScale(), weight: .regular))
                .foregroundColor(periodColor(snapshot: snap, now: now))
                .lineLimit(1)
                .minimumScaleFactor(0.55)
                .modifier(IshaShadowModifier(phase: phase))
        }
    }

    private func periodLabel(snapshot snap: ComputedIslamicDay, now: Date) -> String {
        getSectorDisplayName(
            now: now,
            currentPhase: currentPhase(snapshot: snap, now: now),
            timeline: (duhaStart: snap.timeline.duhaStart, dhuhr: snap.timeline.dhuhr)
        )
    }

    private func periodColor(snapshot snap: ComputedIslamicDay, now: Date) -> Color {
        if periodLabel(snapshot: snap, now: now) == "Jumu'ah" {
            return Color(red: 0.06, green: 0.73, blue: 0.51)
        }
        return Colors.neutralHeadingWhite
    }

    private func currentPhase(snapshot snap: ComputedIslamicDay, now: Date) -> IslamicPhaseId {
        getCurrentPhase(now: now, timeline: snap.timeline)
    }

    private func ringRenderIdentity(snapshot snap: ComputedIslamicDay, now: Date, dialSize: CGFloat) -> String {
        let minuteBucket = Int(now.timeIntervalSince1970 / 60)
        let phase = currentPhase(snapshot: snap, now: now)
        return "\(phase.rawValue)-\(minuteBucket)-\(Int(dialSize.rounded()))"
    }

    /// On Eid, hide the sector line during Duha and Dhuhr. Istiwa stays visible above the holiday name.
    private func shouldSuppressWatchSectorOnEid(snapshot snap: ComputedIslamicDay, now: Date) -> Bool {
        guard formatHijriDateParts(snap.hijriDate).isEid else { return false }
        let pl = periodLabel(snapshot: snap, now: now)
        return pl == "Duha" || pl == "Dhuhr" || pl == "Jumu'ah"
    }
}

private struct IshaShadowModifier: ViewModifier {
    let phase: IslamicPhaseId
    func body(content: Content) -> some View {
        content
    }
}

private struct WatchHijriLabelParts {
    let dayMonth: String
    let dayText: String
    let monthText: String
    let year: String
    let isEid: Bool
    let showsEidHeading: Bool
    let useCompactDayMonth: Bool
    let emphasizedCompactMonth: Bool
    let extraEmphasizedCompactMonth: Bool
}

private func watchMonthFontRatio(_ parts: WatchHijriLabelParts) -> CGFloat {
    if parts.extraEmphasizedCompactMonth { return WATCH_HIJRI_COMPACT_EXTRA_EMPHASIZED_FONT_RATIO }
    if parts.emphasizedCompactMonth { return WATCH_HIJRI_COMPACT_EMPHASIZED_FONT_RATIO }
    if parts.useCompactDayMonth { return WATCH_HIJRI_COMPACT_FONT_RATIO }
    return WATCH_HIJRI_REGULAR_FONT_RATIO
}

/// Year follows the month line after it has shrunk to fit the hole. Long names such as Jumada al-Thani scale down, so the year must use that fitted height rather than the full font box.
private func watchYearTop(snapshot: ComputedIslamicDay, now: Date, metrics: WatchDialMetrics) -> CGFloat {
    let parts = getWatchHijriLabelParts(hijriDate: snapshot.hijriDate, snapshot: snapshot, now: now)
    let dateSize = metrics.dialSize * watchMonthFontRatio(parts) * watchHoleScriptScale()
    let sample = parts.showsEidHeading ? parts.dayText : "\(parts.dayText) \(L10n.uppercasedLabel(parts.monthText))"
    let font = UIFont.systemFont(ofSize: dateSize, weight: .semibold)
    let naturalWidth = (sample as NSString).size(withAttributes: [.font: font]).width
    let fitted = min(1, max(0.58, metrics.maxTextWidth / max(naturalWidth, 1)))
    let visualHeight = dateSize * fitted * 1.05
    return metrics.dateTop + visualHeight + metrics.dialSize * (3.0 / 420.0)
}

/// Stays where it was before the year moved up: one step under the old year position.
private func watchAyyamTop(snapshot: ComputedIslamicDay, now: Date, metrics: WatchDialMetrics) -> CGFloat {
    let parts = getWatchHijriLabelParts(hijriDate: snapshot.hijriDate, snapshot: snapshot, now: now)
    let dateLine = metrics.dialSize * watchMonthFontRatio(parts) * watchHoleScriptScale()
    let yearLine = metrics.dialSize * WATCH_HIJRI_YEAR_FONT_RATIO * watchHoleScriptScale()
    let previousYearTop = metrics.dateTop + dateLine * 1.18 + metrics.dialSize * (2.0 / 420.0)
    return previousYearTop + yearLine * 1.05 + metrics.dialSize * (6.0 / 420.0)
}

private func getWatchHijriLabelParts(
    hijriDate: HijriDate,
    snapshot: ComputedIslamicDay,
    now: Date
) -> WatchHijriLabelParts {
    let parts = formatHijriDateParts(hijriDate)
    let monthName = L10n.hijriMonthName(index: hijriDate.monthNumber - 1)
    let isEid = parts.isEid
    let showsEidHeading = isEid
    let dayText = showsEidHeading ? L10n.eidHoleTitle(monthNumber: hijriDate.monthNumber, day: hijriDate.day) : String(hijriDate.day)
    let monthText = showsEidHeading ? "" : monthName
    let sizingCount = (showsEidHeading ? dayText : monthName).count
    return WatchHijriLabelParts(
        dayMonth: parts.dayMonth,
        dayText: dayText,
        monthText: monthText,
        year: parts.year,
        isEid: isEid,
        showsEidHeading: showsEidHeading,
        useCompactDayMonth: sizingCount >= 13,
        emphasizedCompactMonth: sizingCount >= 14,
        extraEmphasizedCompactMonth: sizingCount >= 16
    )
}

private struct HijriEngravedLabelsModifier: ViewModifier {
    let isEid: Bool

    func body(content: Content) -> some View {
        let hi = isEid ? Color.white.opacity(0.32) : Color.white.opacity(0.24)
        let lo = isEid ? Color.black.opacity(0.42) : Color.black.opacity(0.52)
        content
            .shadow(color: hi, radius: 0, x: 0, y: -0.5)
            .shadow(color: lo, radius: 0, x: 0, y: 0.9)
            .shadow(color: lo.opacity(0.38), radius: 1.2, x: 0, y: 1.3)
    }
}

private struct HijriDayMonthLabel: View {
    private let parts: WatchHijriLabelParts
    private let dialSize: CGFloat
    private let maxTextWidth: CGFloat

    init(snapshot: ComputedIslamicDay, now: Date, dialSize: CGFloat, maxTextWidth: CGFloat) {
        self.parts = getWatchHijriLabelParts(
            hijriDate: snapshot.hijriDate,
            snapshot: snapshot,
            now: now
        )
        self.dialSize = dialSize
        self.maxTextWidth = maxTextWidth
    }

    @State private var pulseBright = false

    var body: some View {
        let monthFontRatio: CGFloat = {
            if parts.extraEmphasizedCompactMonth { return WATCH_HIJRI_COMPACT_EXTRA_EMPHASIZED_FONT_RATIO }
            if parts.emphasizedCompactMonth { return WATCH_HIJRI_COMPACT_EMPHASIZED_FONT_RATIO }
            if parts.useCompactDayMonth { return WATCH_HIJRI_COMPACT_FONT_RATIO }
            return WATCH_HIJRI_REGULAR_FONT_RATIO
        }()

        let monthSize = dialSize * monthFontRatio * watchHoleScriptScale()
        let content: Text = {
            if parts.showsEidHeading {
                return Text(parts.dayText)
                    .font(.system(size: monthSize, weight: .semibold))
            }

            return
                Text(parts.dayText)
                .font(.system(size: monthSize, weight: .semibold))
                + Text(" ")
                .font(.system(size: monthSize, weight: .semibold))
                + Text(L10n.uppercasedLabel(parts.monthText))
                .font(.system(size: monthSize, weight: .semibold))
        }()

        content
            .lineLimit(1)
            .minimumScaleFactor(0.58)
            .allowsTightening(true)
            .frame(width: maxTextWidth)
            .foregroundColor(parts.isEid ? Color(red: 0.06, green: 0.73, blue: 0.51) : Colors.primaryGoldBright)
            .modifier(HijriEngravedLabelsModifier(isEid: parts.isEid))
            .brightness(pulseBright ? 0.05 : -0.025)
            .onAppear {
                withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                    pulseBright = true
                }
            }
    }
}

private struct HijriYearLabel: View {
    private let parts: WatchHijriLabelParts
    private let isVisible: Bool
    private let dialSize: CGFloat
    private let maxTextWidth: CGFloat

    init(snapshot: ComputedIslamicDay, now: Date, isVisible: Bool = true, dialSize: CGFloat, maxTextWidth: CGFloat) {
        self.parts = getWatchHijriLabelParts(
            hijriDate: snapshot.hijriDate,
            snapshot: snapshot,
            now: now
        )
        self.isVisible = isVisible
        self.dialSize = dialSize
        self.maxTextWidth = maxTextWidth
    }

    @State private var pulseBright = false

    var body: some View {
        Group {
            if isVisible {
                Text(parts.year)
                    .font(.system(size: dialSize * WATCH_HIJRI_YEAR_FONT_RATIO * watchHoleScriptScale(), weight: .semibold))
                    .frame(width: maxTextWidth)
                    .foregroundColor(parts.isEid ? Color(red: 0.06, green: 0.73, blue: 0.51) : Colors.secondaryGoldBright)
                    .modifier(HijriEngravedLabelsModifier(isEid: parts.isEid))
            }
        }
        .brightness(pulseBright ? 0.05 : -0.025)
        .onAppear {
            withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
                pulseBright = true
            }
        }
    }
}

#Preview {
    ContentView()
}
