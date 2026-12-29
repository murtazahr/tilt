import SwiftUI
import TiltCore

struct PanelView: View {
    @ObservedObject var model: TiltModel

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(status).font(.headline)
                    Text(detail).font(.subheadline).foregroundStyle(.secondary)
                }
                Spacer()
                Toggle("Tilt privacy", isOn: $model.isEnabled).toggleStyle(.switch).labelsHidden()
            }

            if model.angle != nil {
                HingeDial(angle: model.angle ?? 0, privateAngle: $model.privateAngle)
                    .frame(height: 168)
                    .opacity(model.isEnabled ? 1 : 0.5)

                HStack {
                    Button("Use Current Tilt") { model.useCurrentAngle() }
                        .disabled(!canUseCurrentAngle)
                        .help(canUseCurrentAngle ? "Go private at the angle the lid is at now"
                                                 : "Tilt the lid between 20° and 100° first")
                    Spacer()
                    Button("Preview") { model.preview() }.disabled(model.isPreviewing)
                }

                Divider()

                Picker("Style", selection: $model.style) {
                    Text("Frost").tag(CoverStyle.frost)
                    Text("Dim").tag(CoverStyle.dim)
                }
                .pickerStyle(.segmented)

                Toggle("Cover external displays too", isOn: $model.includeExternalDisplays)
                Toggle("Open at login", isOn: Binding(get: { model.opensAtLogin }, set: model.setOpensAtLogin))
                if let error = model.loginItemError {
                    Text(error).font(.caption).foregroundStyle(.red).fixedSize(horizontal: false, vertical: true)
                }
            }

            Divider()
            HStack {
                Text("⌃⌥⌘T turns it on or off").font(.caption).foregroundStyle(.secondary)
                Spacer()
                Button("Quit") { NSApp.terminate(nil) }.buttonStyle(.borderless)
            }
        }
        .padding(16)
        .frame(width: 300)
    }

    private var canUseCurrentAngle: Bool {
        model.angle.map(PrivacyCurve.allowedAngles.contains) ?? false
    }

    private var status: String {
        guard model.angle != nil else { return "No hinge sensor found" }
        if model.isPreviewing { return "Previewing" }
        guard model.isEnabled else { return "Off" }
        switch model.targetCoverage {
        case 0: return "Screen is clear"
        case 1: return "Screen is private"
        default: return "Partly covered"
        }
    }

    private var detail: String {
        guard model.angle != nil else { return "This Mac doesn't report its lid angle." }
        return "Tilt the lid to \(Int(model.privateAngle))° to hide it"
    }
}

/// Side view of the laptop. The lid follows the real one; the handle on the arc sets the private angle.
struct HingeDial: View {
    let angle: Double
    @Binding var privateAngle: Double

    var body: some View {
        GeometryReader { geo in
            let radius = min(geo.size.height - 34, geo.size.width / 2 - 24)
            let hinge = CGPoint(x: geo.size.width / 2, y: geo.size.height - 12)
            let curve = PrivacyCurve(privateAngle: privateAngle)
            let handle = point(privateAngle, radius, hinge)

            ZStack {
                wedge(0, curve.privateAngle, radius, hinge).fill(Color.accentColor.opacity(0.28))
                wedge(curve.privateAngle, curve.clearAngle, radius, hinge).fill(Color.accentColor.opacity(0.1))
                line(from: hinge, to: point(0, radius, hinge)).stroke(.secondary, style: .init(lineWidth: 6, lineCap: .round))
                line(from: hinge, to: handle).stroke(Color.accentColor, style: .init(lineWidth: 1, dash: [3, 3]))
                line(from: hinge, to: point(angle, radius - 10, hinge))
                    .stroke(.primary, style: .init(lineWidth: 5, lineCap: .round))
                    .animation(.easeOut(duration: 0.12), value: angle)

                Text("\(Int(angle))°")
                    .font(.system(.title3, design: .rounded).monospacedDigit().weight(.semibold))
                    .position(x: 30, y: 14)
                    .accessibilityLabel("Lid is at \(Int(angle)) degrees")

                Circle().fill(Color.accentColor)
                    .overlay(Circle().stroke(.white, lineWidth: 2))
                    .frame(width: 18, height: 18)
                    .position(handle)
                Text("\(Int(privateAngle))°")
                    .font(.caption.monospacedDigit().weight(.medium))
                    .position(point(privateAngle, radius + 22, hinge))
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
                let degrees = atan2(hinge.y - drag.location.y, drag.location.x - hinge.x) * 180 / .pi
                privateAngle = PrivacyCurve(privateAngle: degrees.rounded()).privateAngle
            })
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Private angle")
        .accessibilityValue("\(Int(privateAngle)) degrees. Lid is at \(Int(angle)) degrees")
        .accessibilityAdjustableAction { direction in
            let step = direction == .increment ? 5.0 : -5.0
            privateAngle = PrivacyCurve(privateAngle: privateAngle + step).privateAngle
        }
    }

    private func point(_ degrees: Double, _ radius: Double, _ hinge: CGPoint) -> CGPoint {
        let r = degrees * .pi / 180
        return CGPoint(x: hinge.x + radius * cos(r), y: hinge.y - radius * sin(r))
    }

    private func line(from a: CGPoint, to b: CGPoint) -> Path {
        Path { $0.move(to: a); $0.addLine(to: b) }
    }

    private func wedge(_ from: Double, _ to: Double, _ radius: Double, _ hinge: CGPoint) -> Path {
        Path {
            $0.move(to: hinge)
            $0.addArc(center: hinge, radius: radius, startAngle: .degrees(-from), endAngle: .degrees(-to), clockwise: true)
            $0.closeSubpath()
        }
    }
}
