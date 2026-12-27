// SPDX-License-Identifier: GPL-3.0-or-later
import SwiftUI

/// Minimalist Newton-style N. mark.
struct NexoraStrip: View {
    var body: some View {
        HStack(spacing:0) {
            Text(verbatim:"N").font(.system(size:80,weight:.bold)).foregroundStyle(Color.paper.opacity(0.18))
            Text(verbatim:".").font(.system(size:80,weight:.bold)).foregroundStyle(Color.signal.opacity(0.45))
        }
    }
}

/// Newton-style N. app mark.
struct NexoraMark: View {
    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)
            ZStack {
                RoundedRectangle(cornerRadius: s * 0.23, style: .continuous)
                    .fill(Color(rgb: 0x0A0A0A))
                    .overlay(RoundedRectangle(cornerRadius: s * 0.23, style: .continuous).strokeBorder(Color.white.opacity(0.14), lineWidth: max(1, s * 0.015)))
                HStack(spacing: 0) {
                    Text(verbatim: "N").font(.system(size: s * 0.52, weight: .bold)).foregroundStyle(Color.paper)
                    Text(verbatim: ".").font(.system(size: s * 0.52, weight: .bold)).foregroundStyle(Color.signal)
                }
            }
        }.aspectRatio(1, contentMode: .fit).accessibilityHidden(true)
    }
}
