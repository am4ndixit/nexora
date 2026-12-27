// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI

/// Files of an earlier install were found: keep them, or start fresh.
struct EarlierPanel: View {
    @ObservedObject var store: Store
    private func row(_ item: Earlier) -> (symbol: String, title: String, detail: String) {
        switch item {
        case .settings: return ("gamecontroller.fill", "Games & settings", store.library.games.isEmpty ? "No game added yet." : "Ready to use again.")
        case .saves: return ("externaldrive.fill", "Saves", "Always kept, whatever you choose.")
        case .shaders: return ("sparkles", "Shaders", "Keep them and the game starts faster.")
        case .engine: return ("cpu.fill", "Engine", Installer.ready ? "Already installed." : "From an earlier version. Nexora brings a newer one.")
        }
    }
    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 8) {
                Text(verbatim: "NEXORA")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(Color(rgb: 0x60A5FA))
                Text(tr: "Welcome back")
                    .font(.system(size: 28, weight: .bold))
                    .tracking(-0.8)
                    .foregroundStyle(Color(rgb: 0xFAFAFA))
                    .accessibilityAddTraits(.isHeader)
                Text(tr: "Previous Nexora files were found on this Mac.")
                    .font(.system(size: 13.5))
                    .foregroundStyle(Color(rgb: 0xA3A3A3))
            }

            VStack(spacing: 10) {
                ForEach(store.earlier) { item in
                    let text = row(item)
                    HStack(spacing: 14) {
                        Image(systemName: text.symbol)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color(rgb: 0x60A5FA))
                            .frame(width: 32, height: 32)
                            .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color.white.opacity(0.05)))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(tr: text.title)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Color(rgb: 0xFAFAFA))
                            Text(tr: text.detail)
                                .font(.system(size: 12))
                                .foregroundStyle(Color(rgb: 0xA3A3A3))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color(rgb: 0x111111))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.white.opacity(0.10), lineWidth: 1))
                    )
                    .accessibilityElement(children: .combine)
                }
            }

            VStack(spacing: 10) {
                Button { store.keepEarlier() } label: {
                    Text(tr: "Keep Everything")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color(rgb: 0xFAFAFA))
                        .frame(maxWidth: .infinity)
                        .frame(height: 42)
                        .background(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(LinearGradient(colors: [Color(rgb: 0x123C9A), Color(rgb: 0x1763D5), Color(rgb: 0x1746A0)], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Color(rgb: 0xAECFFF).opacity(0.55), lineWidth: 1))
                        )
                }
                .buttonStyle(.plain)
                .keyboardShortcut(.defaultAction)

                Button { store.startFresh() } label: {
                    Text(tr: "Start Fresh")
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundStyle(Color(rgb: 0xA3A3A3))
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                Text(tr: "Start Fresh moves settings and shaders to Trash. Saves and engine stay.")
                    .font(.system(size: 11.5))
                    .foregroundStyle(Color(rgb: 0xA3A3A3))
            }
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(28)
        .frame(width: 460)
        .background(Color(rgb: 0x0A0A0A))
        .foregroundStyle(Color(rgb: 0xFAFAFA))
        .environment(\.colorScheme, .dark)
        .tint(Color.signal)
        .environment(\.layoutDirection, store.language.rightToLeft ? .rightToLeft : .leftToRight)
    }
}
