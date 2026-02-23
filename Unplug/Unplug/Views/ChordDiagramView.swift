import SwiftUI

struct ChordDiagramView: View {
    let chord: ChordDefinition?
    let accentColor: Color
    let animationKey: Int
    let leftHanded: Bool

    // Viewport constants from React prototype
    private let w: CGFloat = 310
    private let h: CGFloat = 380
    private let padL: CGFloat = 52
    private let padR: CGFloat = 38
    private let padT: CGFloat = 52
    private let padB: CGFloat = 28
    private let fretCount: Int = 5
    private let dotR: CGFloat = 16
    private let stringWidths: [CGFloat] = [2.8, 2.3, 1.8, 1.4, 1.1, 0.9]

    private var sS: CGFloat { (w - padL - padR) / 5 }
    private var fS: CGFloat { (h - padT - padB) / CGFloat(fretCount) }

    var body: some View {
        if let chord {
            diagramContent(chord)
                .scaleEffect(x: leftHanded ? -1 : 1, y: 1)
                .id(animationKey)
        } else {
            placeholderDiagram
        }
    }

    // MARK: - Placeholder for missing chords

    private var placeholderDiagram: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(
                    LinearGradient(
                        colors: [AppColors.fretboardTop, AppColors.fretboardBottom],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .frame(width: sS * 5 + 16, height: fS * CGFloat(fretCount) + 4)

            Text("?")
                .font(AppFonts.outfit(48, weight: .ultraLight))
                .foregroundStyle(AppColors.textSecondary.opacity(0.5))
        }
        .frame(width: w, height: h)
    }

    // MARK: - Full diagram

    private func diagramContent(_ chord: ChordDefinition) -> some View {
        let minFret = max(0, chord.startFret)

        return Canvas { context, size in
            // Layer 1: Fretboard background
            let fbRect = CGRect(
                x: padL - 8, y: padT - 2,
                width: sS * 5 + 16, height: fS * CGFloat(fretCount) + 4
            )
            let fbPath = Path(roundedRect: fbRect, cornerRadius: 4)
            context.fill(fbPath, with: .linearGradient(
                Gradient(colors: [AppColors.fretboardTop, AppColors.fretboardBottom]),
                startPoint: CGPoint(x: 0, y: fbRect.minY),
                endPoint: CGPoint(x: 0, y: fbRect.maxY)
            ))

            // Layer 2: Fret lines
            for i in 0...fretCount {
                let y = padT + CGFloat(i) * fS
                var mainLine = Path()
                mainLine.move(to: CGPoint(x: padL - 4, y: y))
                mainLine.addLine(to: CGPoint(x: padL + sS * 5 + 4, y: y))
                context.stroke(mainLine, with: .color(AppColors.fretLine), lineWidth: 1.5)

                var highlight = Path()
                highlight.move(to: CGPoint(x: padL - 4, y: y + 0.5))
                highlight.addLine(to: CGPoint(x: padL + sS * 5 + 4, y: y + 0.5))
                context.stroke(highlight, with: .color(AppColors.fretHighlight), lineWidth: 0.5)
            }

            // Layer 3: Inlay dots
            for f in [2, 4] {
                if f >= minFret && f < minFret + fretCount {
                    let cx = padL + sS * 2.5
                    let cy = padT + (CGFloat(f - minFret) + 0.5) * fS
                    let dotPath = Path(ellipseIn: CGRect(x: cx - 4, y: cy - 4, width: 8, height: 8))
                    context.fill(dotPath, with: .color(AppColors.inlayDot.opacity(0.6)))
                }
            }

            // Layer 4: Nut or fret label
            if minFret == 0 {
                let nutRect = CGRect(x: padL - 5, y: padT - 8, width: sS * 5 + 10, height: 8)
                context.fill(Path(roundedRect: nutRect, cornerRadius: 2), with: .color(AppColors.nutBone))
                let nutHighlightRect = CGRect(x: padL - 5, y: padT - 8, width: sS * 5 + 10, height: 3)
                context.fill(Path(roundedRect: nutHighlightRect, cornerRadius: 1.5), with: .color(AppColors.nutHighlight))
            } else {
                let label = Text("\(minFret + 1)fr")
                    .font(AppFonts.outfit(13, weight: .medium))
                    .foregroundStyle(AppColors.textSecondary)
                context.draw(label, at: CGPoint(x: padL - 24, y: padT + fS / 2))
            }

            // Layer 5: Strings
            for i in 0..<6 {
                let x = padL + CGFloat(i) * sS
                let isMuted = chord.frets[i] == -1
                var stringPath = Path()
                stringPath.move(to: CGPoint(x: x, y: padT))
                stringPath.addLine(to: CGPoint(x: x, y: padT + CGFloat(fretCount) * fS))

                if isMuted {
                    context.stroke(stringPath, with: .color(AppColors.stringMuted.opacity(0.3)), lineWidth: stringWidths[i])
                } else {
                    context.stroke(stringPath, with: .color(AppColors.stringPlayed.opacity(0.7)), lineWidth: stringWidths[i])
                    // Accent glow on played strings
                    context.stroke(stringPath, with: .color(accentColor.opacity(0.15)), lineWidth: stringWidths[i] * 0.5)
                }
            }

            // Layer 6: Barre chord
            if chord.barFret > 0 {
                let barredStrings = chord.frets.enumerated().compactMap { i, f in f == chord.barFret ? i : nil }
                if barredStrings.count >= 2 {
                    let first = barredStrings.first!
                    let last = barredStrings.last!
                    let cy = padT + (CGFloat(chord.barFret - minFret) - 0.5) * fS
                    let barRect = CGRect(
                        x: padL + CGFloat(first) * sS - dotR,
                        y: cy - dotR,
                        width: CGFloat(last - first) * sS + dotR * 2,
                        height: dotR * 2
                    )
                    let barPath = Path(roundedRect: barRect, cornerRadius: dotR)
                    context.fill(barPath, with: .linearGradient(
                        Gradient(colors: [accentColor, accentColor.opacity(0.8)]),
                        startPoint: CGPoint(x: 0, y: barRect.minY),
                        endPoint: CGPoint(x: 0, y: barRect.maxY)
                    ))
                }
            }

            // Layer 7: Finger dots
            for i in 0..<6 {
                let fret = chord.frets[i]
                if fret <= 0 { continue }
                if chord.barFret > 0 && fret == chord.barFret { continue }

                let cx = padL + CGFloat(i) * sS
                let cy = padT + (CGFloat(fret - minFret) - 0.5) * fS

                // Dot with gradient
                let dotRect = CGRect(x: cx - dotR, y: cy - dotR, width: dotR * 2, height: dotR * 2)
                let dotPath = Path(ellipseIn: dotRect)
                context.fill(dotPath, with: .linearGradient(
                    Gradient(colors: [accentColor, accentColor.opacity(0.8)]),
                    startPoint: CGPoint(x: 0, y: dotRect.minY),
                    endPoint: CGPoint(x: 0, y: dotRect.maxY)
                ))

                // Finger number
                let finger = chord.fingers[i]
                if !finger.isEmpty {
                    let fingerText = Text(finger)
                        .font(AppFonts.outfit(12, weight: .bold))
                        .foregroundStyle(.black)
                    context.draw(fingerText, at: CGPoint(x: cx, y: cy))
                }
            }

            // Layer 8: Open and muted markers above nut
            for i in 0..<6 {
                let cx = padL + CGFloat(i) * sS
                let my = padT - 22

                if chord.frets[i] == 0 {
                    // Open marker
                    let ringRect = CGRect(x: cx - 7, y: my - 7, width: 14, height: 14)
                    context.stroke(Path(ellipseIn: ringRect), with: .color(accentColor.opacity(0.8)), lineWidth: 2)
                } else if chord.frets[i] == -1 {
                    // Muted marker
                    let xText = Text("×")
                        .font(AppFonts.outfit(14, weight: .semibold))
                        .foregroundStyle(Color(hex: 0x333333))
                    context.draw(xText, at: CGPoint(x: cx, y: my))
                }
            }
        }
        .frame(width: w, height: h)
    }
}
