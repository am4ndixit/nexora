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

private struct NewtonSection<Content: View>: View {
    let eyebrow: String
    @ViewBuilder let content: () -> Content
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(tr(eyebrow).uppercased())
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .tracking(1.2)
                .foregroundStyle(newtonEyebrow)
                .padding(.leading, 4)
            VStack(spacing: 0) {
                content()
            }
            .background(newtonBg, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(newtonBorder, lineWidth: 1))
        }
        .padding(.top, 18)
    }
}

private struct NewtonRow<Control: View>: View {
    let title: String
    var detail: String? = nil
    var reset: (() -> Void)? = nil
    @ViewBuilder let control: () -> Control
    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(tr(title))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(newtonText)
                if let detail, !detail.isEmpty {
                    Text(tr(detail))
                        .font(.system(size: 12))
                        .foregroundStyle(newtonMuted)
                }
            }
            Spacer(minLength: 12)
            if let reset {
                Button(action: reset) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(newtonMuted)
                }
                .buttonStyle(.plain)
                .help(tr("Reset"))
            }
            control()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 13)
    }
}

private var newtonDivider: some View {
    Rectangle().fill(Color.white.opacity(0.08)).frame(height: 1).padding(.horizontal, 18)
}

struct Adjustment: View {
    let name: String
    var detail: String? = nil
    @Binding var value: Int
    let range: ClosedRange<Int>
    let step: Int
    var reset: (() -> Void)? = nil
    var body: some View {
        NewtonRow(title: name, detail: detail, reset: reset) {
            HStack(spacing: 10) {
                Slider(
                    value: Binding(
                        get: { Double(min(range.upperBound, max(range.lowerBound, value))) },
                        set: { value = min(range.upperBound, max(range.lowerBound, Int(($0 / Double(step)).rounded()) * step)) }
                    ),
                    in: Double(range.lowerBound)...Double(range.upperBound)
                )
                .frame(width: 160)
                .tint(newtonBlue)
                .accessibilityLabel(tr(name))
                Text(tr: "\(value)%")
                    .font(.system(size: 13, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(newtonMuted)
                    .frame(width: 44, alignment: .trailing)
            }
        }
    }
}

struct GraphicsPanel: View {
    @ObservedObject var store: Store
    var body: some View {
        if store.performanceOpen { PerformanceView(store: store) } else { settings }
    }
    private var tune: Binding<Graphics> { $store.library.graphics }
    private func undo(_ changed: Bool, _ back: @escaping (inout Graphics) -> Void) -> (() -> Void)? {
        guard changed, !store.locked, store.canTune else { return nil }
        return { var next = store.library.graphics; back(&next); store.library.graphics = next }
    }
    private var why: String {
        let g = store.library.graphics
        guard store.library.automatic else { return "Manual override. Select Automatic to reset." }
        return "Automatic: \(g.base.name) (\(Hardware.chip), \(Hardware.memory) GB)."
    }
    @ViewBuilder private var picture: some View {
        let config = store.library.graphics
        let base = store.profile(config.base)
        NewtonSection(eyebrow: "Picture") {
            NewtonRow(title: "Resolution", detail: "MetalFX target", reset: undo(config.output != base.output) { $0.output = base.output }) {
                GlassPicker(tune.output, Output.allCases.map { ($0, $0.name) })
            }
            newtonDivider
            Adjustment(
                name: "Render scale",
                detail: config.percent == config.most ? "Maximum" : nil,
                value: Binding(get: { config.percent }, set: { store.library.graphics.scale = $0 }),
                range: 40...config.most,
                step: config.most % 5 == 0 ? 5 : 1,
                reset: undo(config.percent != base.percent) { $0.scale = base.scale }
            )
            newtonDivider
            Adjustment(
                name: "Sharpness",
                value: Binding(
                    get: { store.game?.linked == true && config.sharpness == nil && config.base.id == 5 ? 50 : config.sharpen },
                    set: { store.library.graphics.sharpness = $0 }
                ),
                range: 0...100,
                step: 5,
                reset: undo(config.sharpen != base.sharpen) { $0.sharpness = base.sharpen }
            ).disabled(!config.base.temporal)
        }
    }
    @ViewBuilder private var motion: some View {
        let config = store.library.graphics
        let base = store.profile(config.base)
        NewtonSection(eyebrow: "Motion") {
            NewtonRow(
                title: "Frame rate",
                detail: config.pacing == 0 && config.resolvedRate() != nil && store.modernEngine ? "Auto (\(config.resolvedRate()!) FPS cap)" : "Maximum FPS",
                reset: undo(config.pacing != base.pacing) { $0.presentHz = base.presentHz }
            ) {
                GlassPicker(Binding(get: { config.pacing }, set: { store.library.graphics.presentHz = $0 == 0 ? nil : $0 }),
                            [(0, "Auto")] + Graphics.rates.map { ($0, "\($0)") })
            }
            newtonDivider
            NewtonRow(
                title: "Frame generation",
                detail: !Graphics.modern ? "Requires macOS 26+" : config.motion,
                reset: undo(config.frames != base.frames) { $0.generate(base.frames) }
            ) {
                GlassPicker(Binding(get: { config.frames }, set: { store.library.graphics.generate($0) }), [(1, "Off"), (2, "2x"), (3, "3x"), (4, "4x")])
                    .disabled(!config.base.temporal || !Graphics.modern)
            }
        }
    }
    @ViewBuilder private var window: some View {
        NewtonSection(eyebrow: "Display") {
            if store.game?.supportsTuning != false {
                NewtonRow(title: "Full screen") {
                    Toggle(tr("Full screen"), isOn: Binding(get: { store.library.options.fullscreen == true }, set: { store.library.options.fullscreen = $0 }))
                        .toggleStyle(.switch).labelsHidden()
                }
                newtonDivider
            }
            NewtonRow(title: "Show frame rate", detail: store.modernEngine ? "FPS, CPU, and GPU overlay" : nil) {
                Toggle(tr("Show frame rate"), isOn: $store.library.options.hud)
                    .toggleStyle(.switch).labelsHidden()
            }
        }.disabled(store.locked)
    }
    private var settings: some View {
        PageView(title: "Graphics", detail: "Applies on next launch") {
            if store.game?.previous != nil { Button(tr("Restore Last Run")) { store.restoreProfile() }.glassButton().disabled(store.locked) }
            Button(tr("Benchmark")) { store.performanceOpen = true }.glassButton()
        } content: {
            VStack(alignment: .leading, spacing: 10) {
                ModePicker(store: store)
                Text(tr: !store.canTune && store.game != nil ? "External launcher uses its own presets." : why)
                    .font(.system(size: 12))
                    .foregroundStyle(newtonMuted)
                    .padding(.leading, 4)
            }.padding(.top, 16)
            Inspector(config: store.library.graphics, modern: store.modernEngine).padding(.top, 16)
            Group { picture; motion }.disabled(store.locked || !store.canTune)
            window
        }
    }
}

/// How one frame reaches the display, drawn to scale from the settings below it.
struct Inspector: View {
    let config: Graphics
    let modern: Bool
    private var screen: CGSize {
        guard let screen = NSScreen.main else { return CGSize(width: 2560, height: 1600) }
        return CGSize(width: screen.frame.width * screen.backingScaleFactor, height: screen.frame.height * screen.backingScaleFactor)
    }
    private static func pixels(_ text: String) -> CGSize {
        let part = text.split(whereSeparator: { !$0.isNumber }).compactMap { Double($0) }
        return part.count == 2 ? CGSize(width: part[0], height: part[1]) : CGSize(width: 1920, height: 1080)
    }
    private var sizes: some View {
        let small = Self.pixels(config.render), full = Self.pixels(config.output.dimensions)
        let fit = min(screen.width / full.width, screen.height / full.height)
        let last = CGSize(width: full.width * fit, height: full.height * fit)
        let unit = 236 / max(last.width, 1)
        func frame(_ size: CGSize, _ color: Color, _ line: CGFloat) -> some View {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .strokeBorder(color, lineWidth: line)
                .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                .frame(width: size.width * unit, height: size.height * unit)
        }
        return HStack(spacing: 22) {
            ZStack(alignment: .bottomLeading) {
                frame(last, Color.white.opacity(0.45), 1)
                frame(full, newtonEyebrow.opacity(0.85), 1.5)
                frame(small, newtonText, 2).background(Color.white.opacity(0.18), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
            }.accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 11) {
                legend(newtonText, "Rendered", config.render)
                legend(newtonEyebrow, "MetalFX", config.output.dimensions.replacingOccurrences(of: "x", with: " × "))
                legend(Color.white.opacity(0.45), config.sharpScreen != false && Graphics.modern && modern ? "Display" : "Scaled", "\(Int(last.width)) × \(Int(last.height))")
            }
        }
    }
    private func legend(_ color: Color, _ name: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 9) {
            RoundedRectangle(cornerRadius: 3).fill(color).frame(width: 10, height: 10)
            VStack(alignment: .leading, spacing: 1) {
                Text(tr: value).font(.system(size: 14, weight: .semibold)).monospacedDigit().foregroundStyle(newtonText)
                Text(tr: name).font(.system(size: 11)).foregroundStyle(Color.white.opacity(0.75))
            }
        }.accessibilityElement(children: .combine)
    }
    private var frames: some View {
        let rate = config.resolvedRate() ?? 30
        return VStack(alignment: .leading, spacing: 9) {
            Text(tr: config.fg ? "Up to \(rate * config.frames) FPS" : "Up to \(rate) FPS")
                .font(.system(size: 20, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(newtonText)
            HStack(spacing: 4) {
                ForEach(0..<12, id: \.self) { i in
                    let real = i % max(1, config.frames) == 0
                    RoundedRectangle(cornerRadius: 3)
                        .fill(real ? newtonText : Color.white.opacity(0.28))
                        .frame(width: 11, height: 30)
                }
            }.accessibilityHidden(true)
            Text(tr: config.fg ? "\(rate) rendered + MetalFX" : "Native rendering")
                .font(.system(size: 11))
                .foregroundStyle(Color.white.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)
        }.frame(width: 190, alignment: .leading)
    }
    var body: some View {
        HStack(spacing: 24) {
            sizes
            Spacer(minLength: 0)
            Rectangle().fill(Color.white.opacity(0.20)).frame(width: 1, height: 110)
            frames
        }
        .padding(20)
        .background(newtonHeroGradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(newtonHeroBorder, lineWidth: 1))
    }
}
