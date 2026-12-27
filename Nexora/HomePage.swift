// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI

struct HomePage: View {
    @ObservedObject var store: Store

    private var playTitle: String {
        if store.installing { return store.setupProgress.title }
        if store.locked { return store.busy }
        if store.game == nil { return "Add a Game" }
        if store.needsMetalUpdate || store.timingRequired { return "Update and Play" }
        return store.needsEngine ? "Set Up and Play" : "Play"
    }

    private var heroGradient: LinearGradient {
        LinearGradient(
            colors: [Color(rgb: 0x123C9A), Color(rgb: 0x1763D5), Color(rgb: 0x1746A0)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(tr: store.readyLabel)
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundStyle(Color(rgb: 0xAECFFF))
                        .lineLimit(1)
                    Text(verbatim: store.game?.shownTitle ?? tr("Bring your own game"))
                        .font(.system(size: store.game == nil ? 32 : 44, weight: .bold))
                        .tracking(-1.4)
                        .foregroundStyle(Color(rgb: 0xFAFAFA))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
                Spacer(minLength: 0)
                if store.game != nil {
                    Menu {
                        Button(tr("Rename…")) { store.rename() }
                        if store.game?.linked != true {
                            Button(tr("Locate…")) { store.locate() }
                            if let path = store.game?.path {
                                Button(tr("Show in Finder")) {
                                    NSWorkspace.shared.activateFileViewerSelecting([URL(fileURLWithPath: path)])
                                }
                            }
                        }
                        Divider()
                        if store.scene != nil { Button(tr("Remove This Picture")) { store.setScene(kept: false) } }
                        Button(tr("Game Settings…")) { store.page = .setup }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color(rgb: 0xFAFAFA))
                            .frame(width: 36, height: 36)
                            .background(Circle().fill(Color.white.opacity(0.12)))
                            .overlay(Circle().strokeBorder(Color(rgb: 0xAECFFF).opacity(0.35), lineWidth: 1))
                    }
                    .menuStyle(.button)
                    .menuIndicator(.hidden)
                    .buttonStyle(.plain)
                    .disabled(store.locked)
                    .help(tr("Game options"))
                    .accessibilityLabel(tr("Game options"))
                }
            }

            HStack(spacing: 12) {
                Button { store.launch() } label: {
                    HStack(spacing: 8) {
                        Image(systemName: store.locked ? "hourglass" : store.game == nil ? "plus" : "play.fill")
                            .font(.system(size: 13, weight: .semibold))
                        Text(tr: playTitle)
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundStyle(Color(rgb: 0x0A0A0A))
                    .padding(.horizontal, 20)
                    .frame(height: 40)
                    .background(RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color(rgb: 0xFAFAFA)))
                }
                .buttonStyle(.plain)
                .disabled(store.locked)
                .keyboardShortcut(.return, modifiers: .command)

                if store.game == nil && store.needsEngine {
                    Button { store.page = .setup } label: {
                        Text(tr: "Get the Engine")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Color(rgb: 0xFAFAFA))
                            .padding(.horizontal, 16)
                            .frame(height: 40)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color.white.opacity(0.10))
                                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Color(rgb: 0xAECFFF).opacity(0.35), lineWidth: 1))
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(store.locked)
                }

                Spacer(minLength: 0)

                if store.game != nil && store.game?.supportsTuning != false {
                    Toggle(tr("Full screen"), isOn: Binding(
                        get: { store.library.options.fullscreen == true },
                        set: { store.library.options.fullscreen = $0 }
                    ))
                    .toggleStyle(.switch)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color(rgb: 0xFAFAFA))
                    .disabled(store.locked)
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(heroGradient)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color(rgb: 0xAECFFF).opacity(0.65), lineWidth: 1)
                )
        )
    }

    private func newtonCard<Content: View>(
        title: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(tr: title)
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(Color(rgb: 0xA3A3A3))
                Spacer(minLength: 0)
                if let actionTitle, let action {
                    Button(tr(actionTitle), action: action)
                        .buttonStyle(.plain)
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(Color.accentBlue)
                }
            }
            content()
            Spacer(minLength: 0)
        }
        .padding(18)
        .frame(maxWidth: .infinity, minHeight: 116, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color(rgb: 0x0A0A0A))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
                )
        )
    }

    private var graphicsCard: some View {
        let config = store.library.graphics
        return newtonCard(title: store.library.automatic ? "Graphics · Auto" : "Graphics", actionTitle: "Adjust") {
            store.page = .graphics
        } content: {
            Text(tr: config.base.name)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(Color(rgb: 0xFAFAFA))
                .lineLimit(1)
            Text(tr: "\(config.render) to \(config.output.name)" + (config.fg ? " · \(config.frames)x" : ""))
                .font(.system(size: 12))
                .monospacedDigit()
                .foregroundStyle(Color(rgb: 0xA3A3A3))
                .lineLimit(1)
        }
    }

    private var sessionCard: some View {
        newtonCard(title: store.tracking ? "Now" : "Last Session") {
            if store.tracking, let sample = store.sample {
                Text(tr: String(format: "%.0f FPS", sample.total))
                    .font(.system(size: 18, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Color(rgb: 0xFAFAFA))
                Text(tr: String(format: "%.0f rendered", sample.real))
                    .font(.system(size: 12))
                    .monospacedDigit()
                    .foregroundStyle(Color(rgb: 0xA3A3A3))
            } else if store.tracking {
                Text(tr: "Starting")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color(rgb: 0xFAFAFA))
                Text(tr: store.readyLabel)
                    .font(.system(size: 12))
                    .foregroundStyle(Color(rgb: 0xA3A3A3))
                    .lineLimit(1)
            } else if let last = store.game?.lastPlay {
                Text(tr: String(format: "%.0f FPS", last.shown))
                    .font(.system(size: 18, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Color(rgb: 0xFAFAFA))
                Text(tr: last.date.formatted(.relative(presentation: .named).locale(store.language.dates)) + " · " + PlayLog.length(last.seconds))
                    .font(.system(size: 12))
                    .foregroundStyle(Color(rgb: 0xA3A3A3))
                    .lineLimit(1)
            } else {
                Text(tr: "Not played yet")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color(rgb: 0xFAFAFA))
                Text(tr: "Frame rate and play time appear here.")
                    .font(.system(size: 12))
                    .foregroundStyle(Color(rgb: 0xA3A3A3))
                    .lineLimit(1)
            }
        }
    }

    private var shadersCard: some View {
        newtonCard(title: "Shaders", actionTitle: "Details") {
            store.page = .shaders
            store.scanCache()
        } content: {
            if store.tracking, let tick = store.shaders.latest, tick.left > 0 {
                Text(tr: "\(tick.left.formatted()) left")
                    .font(.system(size: 18, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Color(rgb: 0xFAFAFA))
                ProgressView(value: store.shaders.fraction)
                    .progressViewStyle(.linear)
            } else {
                Text(tr: (store.cache?.files ?? 0) > 0 ? "\(store.cache!.files.formatted()) saved" : "None saved")
                    .font(.system(size: 18, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(Color(rgb: 0xFAFAFA))
                Text(tr: (store.cache?.files ?? 0) > 0 ? "\(store.cache!.size) on Mac" : "Built on first launch.")
                    .font(.system(size: 12))
                    .foregroundStyle(Color(rgb: 0xA3A3A3))
                    .lineLimit(1)
            }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Spacer(minLength: 0)
            heroCard
            HStack(spacing: 12) {
                ModePicker(store: store)
                Spacer(minLength: 0)
                if store.needsAudioUpdate || store.needsSmoothUpdate || store.needsSteadyUpdate || store.needsPerformanceUpdate || store.outdated || store.engineUpdate != nil {
                    Button(tr("Update the Engine")) { store.page = .setup }
                        .buttonStyle(.plain)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(Color(rgb: 0xFAFAFA))
                        .padding(.horizontal, 14)
                        .frame(height: 36)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(Color(rgb: 0x111111))
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Color.white.opacity(0.10), lineWidth: 1))
                        )
                }
            }
            HStack(spacing: 12) {
                graphicsCard
                sessionCard
                shadersCard
            }
            playtimeCard
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }

    private var playtimeCard: some View {
        let total = store.game?.playTime ?? 0
        let hours = Double(total) / 3600.0
        return HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: "TOTAL PLAYTIME")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(Color(rgb: 0xAECFFF))
                Text(verbatim: String(format: "%.1f hrs", hours))
                    .font(.system(size: 28, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(Color(rgb: 0xFAFAFA))
            }
            Spacer(minLength: 0)
            Text(tr: total > 0 ? PlayLog.length(total) : "No sessions recorded yet")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color(rgb: 0xAECFFF))
        }
        .padding(.horizontal, 22)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(heroGradient)
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(Color(rgb: 0xAECFFF).opacity(0.55), lineWidth: 1)
                )
        )
    }
}

/// Automatic, or one of the presets by hand.
struct ModePicker: View {
    @ObservedObject var store: Store
    private var selected: Int? {
        if store.library.automatic { return 0 }
        return Preset.visible.filter { $0.name != "Native 40" }.first { store.library.graphics == store.profile($0) }?.id
    }
    var body: some View {
        HStack(spacing: 12) {
            GlassPicker(
                choices: [(0, "Automatic")] + Preset.visible.filter { $0.name != "Native 40" }.map { ($0.id, $0.name) },
                selected: Binding(get: { selected }, set: { id in
                    guard let id else { return }
                    if id == 0 { store.library.automatic = true } else { store.chooseProfile(.find(id)) }
                }),
                height: 36,
                size: 14,
                hint: { $0 == 0 ? "Nexora picks what suits this Mac. Press 0." : "\(Preset.find($0).hint) Press \(Preset.find($0).position)." }
            )
            .disabled(store.locked || store.game?.supportsTuning == false)
            if selected == nil {
                Text(tr: "Your own")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.accentBlue)
            }
        }
    }
}
