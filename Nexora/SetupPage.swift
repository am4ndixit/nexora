// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI

private let newtonBg = Color(red: 0.067, green: 0.067, blue: 0.067) // #111111
private let newtonText = Color(red: 0.98, green: 0.98, blue: 0.98) // #FAFAFA
private let newtonMuted = Color(red: 0.639, green: 0.639, blue: 0.639) // #A3A3A3
private let newtonBlue = Color(red: 0.231, green: 0.51, blue: 0.965) // #3B82F6
private let newtonEyebrow = Color(red: 0.376, green: 0.647, blue: 0.98) // #60A5FA
private let newtonBorder = Color.white.opacity(0.10)
private let newtonHeroBorder = Color(red: 0.682, green: 0.812, blue: 1.0).opacity(0.65) // #AECFFF
private let newtonHeroGradient = LinearGradient(
    colors: [
        Color(red: 0.071, green: 0.235, blue: 0.604), // #123C9A
        Color(red: 0.090, green: 0.388, blue: 0.835), // #1763D5
        Color(red: 0.090, green: 0.275, blue: 0.627)  // #1746A0
    ],
    startPoint: .topLeading,
    endPoint: .bottomTrailing
)

private struct NewtonCard<Content: View>: View {
    let eyebrow: String
    let title: String
    var detail: String? = nil
    @ViewBuilder let actions: () -> Content
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(tr(eyebrow).uppercased())
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .tracking(1.2)
                .foregroundStyle(newtonEyebrow)
            VStack(alignment: .leading, spacing: 4) {
                Text(tr(title))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(newtonText)
                    .lineLimit(1)
                if let detail, !detail.isEmpty {
                    Text(tr(detail))
                        .font(.system(size: 12))
                        .foregroundStyle(newtonMuted)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 4)
            HStack(spacing: 8) {
                actions()
            }
        }
        .frame(maxWidth: .infinity, minHeight: 132, alignment: .topLeading)
        .padding(18)
        .background(newtonBg, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(newtonBorder, lineWidth: 1))
    }
}

struct SetupPage: View {
    @ObservedObject var store: Store
    private var engineReady: Bool {
        !store.needsEngine && (store.game?.linked == true || store.requirement == nil)
    }
    private func engineHeadline(linked: Bool) -> String {
        if store.needsEngine { return "NEEDS SETUP" }
        if linked { return "READY (EXTERNAL)" }
        if store.requirement != nil { return "NEEDS SETUP" }
        return "READY"
    }
    private func engineSubline(linked: Bool) -> String {
        if store.needsEngine { return "Complete the engine steps below." }
        if linked { return "External launcher" }
        if let item = store.requirement { return item.title }
        if store.outdated || store.engineUpdate != nil || store.needsPerformanceUpdate || store.needsAudioUpdate || store.needsSmoothUpdate || store.needsSteadyUpdate || !store.enhanced {
            return "Update available"
        }
        return store.packed && store.managed ? "Bundled engine installed" : "Engine installed"
    }
    var body: some View {
        let linked = store.game?.linked == true
        let saves = store.game?.saves ?? ""
        let modern = store.modernEngine
        return PageView(title: "Setup", detail: "") {
            Text(tr: store.diskSpace)
                .font(.system(size: 13, design: .monospaced))
                .foregroundStyle(newtonMuted)
        } content: {
            // Top Newton Blue Hero Card: Engine Status
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("ENGINE STATUS")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .tracking(1.2)
                        .foregroundStyle(Color.white.opacity(0.75))
                    Text(tr: engineHeadline(linked: linked))
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(newtonText)
                    Text(tr: engineSubline(linked: linked))
                        .font(.system(size: 13))
                        .foregroundStyle(Color.white.opacity(0.80))
                }
                Spacer()
                if !store.needsEngine && !linked {
                    if let item = store.requirement {
                        Button(tr(item == .tools || item == .rosetta ? "Install" : "Open Page")) { store.openRequirement(item) }.glassButton()
                        if item == .toolkit { Button(tr("Choose .dmg")) { store.chooseToolkit() }.glassButton() }
                        Button(tr("Retry")) { store.install(play: false) }
                            .glassButton()
                            .disabled(item == .toolkit && store.toolkit == nil)
                    } else if store.outdated || store.engineUpdate != nil || store.needsMetalUpdate || store.needsPerformanceUpdate || store.needsAudioUpdate || store.needsSmoothUpdate || store.needsSteadyUpdate || !store.enhanced {
                        Button(tr("Update Engine")) { store.install(play: false) }.glassButton()
                    } else if store.managed {
                        Button(tr("Repair")) { store.install(play: false) }.glassButton()
                    }
                }
                if !store.needsEngine && !store.needsMetalUpdate {
                    Button(tr("Check Setup")) { store.launch(check: true) }.glassButton()
                }
            }
            .padding(22)
            .background(newtonHeroGradient, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(newtonHeroBorder, lineWidth: 1))
            .padding(.top, 16)
            .disabled(store.locked)

            if store.needsEngine {
                EngineSteps(store: store)
            }

            // Clean 2-column grid for Game, Saves, and Language
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)], spacing: 14) {
                NewtonCard(
                    eyebrow: "Game",
                    title: store.game?.name ?? "No game selected",
                    detail: linked ? "External launcher" : (store.game?.path ?? "Select game folder or .exe")
                ) {
                    Button(tr("Add Game")) { store.add() }.glassButton()
                    if store.game != nil && !linked {
                        Button(tr("Locate…")) { store.locate() }.glassButton()
                        Button(tr("Remove")) { store.remove() }.glassButton()
                    }
                }
                .disabled(store.locked)

                NewtonCard(
                    eyebrow: "Shaders",
                    title: (store.cache?.files ?? 0) > 0 ? "\(store.cache!.files.formatted()) · \(store.cache!.size)" : "No shaders loaded",
                    detail: (store.shaders.latest?.left ?? 0) > 0
                        ? "\(store.shaders.latest!.left.formatted()) remaining · \(store.library.cacheRoot?.path ?? "")"
                        : (store.library.cacheRoot?.path ?? "Auto-compile: \(store.library.loadsEveryShader == false ? "Off" : "On")")
                ) {
                    Button(tr("Load…")) { store.loadShaders() }.glassButton(blue: true)
                    Button(tr("Export…")) { store.backupShaders() }.glassButton().disabled((store.cache?.files ?? 0) == 0)
                    Button(tr(store.library.loadsEveryShader == false ? "Auto: Off" : "Auto: On")) {
                        store.library.loadsEveryShader = (store.library.loadsEveryShader == false) ? nil : false
                    }.glassButton()
                }
                .disabled(store.locked)

                NewtonCard(
                    eyebrow: "Saves",
                    title: store.game == nil ? "No game" : (store.hasSaves ? "Available" : "None yet"),
                    detail: modern ? "Managed by Nexora" : (saves.isEmpty ? "Optional" : saves)
                ) {
                    if modern {
                        Button(tr("Show in Finder")) { store.showSaves() }.glassButton()
                    } else {
                        Button(tr("Choose Saves")) { store.chooseSaves() }.glassButton().disabled(store.game == nil)
                    }
                    Button(tr("Back Up…")) { store.backup() }.glassButton().disabled(!store.hasSaves)
                }
                .disabled(store.locked)

                NewtonCard(
                    eyebrow: "Language",
                    title: store.language.name,
                    detail: "Interface language"
                ) {
                    LanguageMenu(store: store)
                }
            }
            .padding(.top, 16)
        }
    }
}

/// A first-time user's path to the engine: what is missing, then the download.
private struct EngineSteps: View {
    @ObservedObject var store: Store
    private let clock = Timer.publish(every: 4, on: .main, in: .common).autoconnect()
    var body: some View {
        let ready = store.absent?.isEmpty == true
        let steps = Installer.steps(packed: store.packed)
        let need = store.packed ? "~1 min, 2 GB" : "~1 hr, 15 GB"
        VStack(alignment: .leading, spacing: 10) {
            Text("ENGINE SETUP")
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .tracking(1.2)
                .foregroundStyle(newtonEyebrow)
                .padding(.leading, 4)
            VStack(spacing: 10) {
                ForEach(Array(steps.enumerated()), id: \.element) { index, item in
                    let done = store.absent.map { !$0.contains(item) } ?? false
                    HStack(spacing: 12) {
                        Image(systemName: done ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 16))
                            .foregroundStyle(done ? newtonBlue : newtonMuted)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(tr: "\(index + 1). \(item.name)")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(newtonText)
                            Text(tr: store.absent == nil ? "Checking…" : done ? "Ready" : item.help)
                                .font(.system(size: 12))
                                .foregroundStyle(newtonMuted)
                        }
                        Spacer()
                        if store.absent != nil, !done {
                            Button(tr(item == .tools || item == .rosetta ? "Install" : "Open Page")) { store.openRequirement(item) }.glassButton()
                            if item == .toolkit { Button(tr("Choose .dmg")) { store.chooseToolkit() }.glassButton() }
                        }
                    }
                }
                Divider().overlay(Color.white.opacity(0.08))
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(tr: store.packed ? "Install Engine" : "Download Engine")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(newtonText)
                        Text(tr: !ready ? "Complete steps above first (\(need))." : "Ready (\(need)).")
                            .font(.system(size: 12))
                            .foregroundStyle(newtonMuted)
                    }
                    Spacer()
                    Button(tr(store.packed ? "Install Engine" : "Download Engine")) { store.install(play: false) }
                        .buttonStyle(GlassStyle(blue: true))
                        .disabled(!ready || store.locked)
                }
            }
            .padding(18)
            .background(newtonBg, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(newtonBorder, lineWidth: 1))
        }
        .padding(.top, 16)
        .onAppear { store.checkSteps() }
        .onReceive(clock) { _ in store.checkSteps() }
    }
}

/// The list of languages in Setup.
struct LanguageMenu: View {
    @ObservedObject var store: Store
    var body: some View {
        Menu {
            ForEach(Language.allCases, id: \.self) { item in
                Toggle(isOn: Binding(get: { store.language == item }, set: { _ in store.choose(item) })) {
                    Text(verbatim: item == .english ? item.name : "\(item.name)  (\(item.englishName))")
                }
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "globe").foregroundStyle(newtonBlue)
                Text(verbatim: store.language.name).foregroundStyle(newtonText)
                Image(systemName: "chevron.down").font(.system(size: 10, weight: .bold)).foregroundStyle(newtonMuted)
            }
        }.menuStyle(.button).buttonStyle(GlassStyle()).menuIndicator(.hidden).accessibilityLabel(tr("Language")).accessibilityValue(store.language.name)
    }
}
