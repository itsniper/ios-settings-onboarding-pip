import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var pip: PipGuideController
    @State private var keyboardEnabled = false
    @State private var showMockSettings = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(red: 0.95, green: 0.95, blue: 0.97)
                    .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        header
                        preview
                        actions
                        statusCard
                        howItWorks
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 32)
                }

                PipHostRepresentable(hostView: pip.hostView)
                    .frame(width: 320, height: 190)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .opacity(0.02)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .navigationDestination(isPresented: $showMockSettings) {
                MockKeyboardSettingsView()
            }
            .onAppear {
                KeyboardStatus.refresh()
                keyboardEnabled = KeyboardStatus.isEnabled.value
                if ProcessInfo.processInfo.arguments.contains("-OpenMockSettings") {
                    showMockSettings = true
                }
                if ProcessInfo.processInfo.arguments.contains("-StartPip") {
                    pip.startFloatingGuide(openSettings: false)
                }
            }
            .onChange(of: pip.requestMockWalkthrough) { _, requested in
                if requested {
                    showMockSettings = true
                    pip.requestMockWalkthrough = false
                }
            }
            .onReceive(KeyboardStatus.isEnabled) { keyboardEnabled = $0 }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Almost there")
                .font(.largeTitle.bold())
            Text("Enable the Flow Guide keyboard, then turn on Allow Full Access. A floating card stays on top of Settings so you don’t lose your place.")
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .padding(.top, 8)
    }

    private var preview: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("FLOATING GUIDE")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            GuideCardView(currentStep: pip.currentStep)
                .shadow(color: .black.opacity(0.16), radius: 16, y: 8)
        }
    }

    private var actions: some View {
        VStack(spacing: 12) {
            Button {
                pip.currentStep = .keyboards
                pip.startFloatingGuide(openSettings: true)
                if !pip.isSupported {
                    showMockSettings = true
                }
            } label: {
                label("Open Settings with floating guide", systemImage: "pip.enter")
            }
            .buttonStyle(PrimaryButtonStyle())
            .accessibilityIdentifier("open-settings-pip")

            Button {
                pip.currentStep = .keyboards
                showMockSettings = true
            } label: {
                label("In-app Settings walkthrough", systemImage: "rectangle.on.rectangle")
            }
            .buttonStyle(SecondaryButtonStyle())
            .accessibilityIdentifier("open-mock-settings")

            if pip.isPictureInPictureActive {
                Button {
                    pip.stop()
                } label: {
                    label("Stop floating guide", systemImage: "pip.exit")
                }
                .buttonStyle(SecondaryButtonStyle())
                .accessibilityIdentifier("stop-pip")
            }
        }
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Circle()
                    .fill(statusColor)
                    .frame(width: 10, height: 10)
                Text(statusTitle)
                    .font(.headline)
            }
            Text(statusDetail)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let lastError = pip.lastError, pip.status == .failed || pip.status == .unsupported {
                Text(lastError)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
            if let injectionNote = pip.injectionNote {
                Text(injectionNote)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 16) {
                labeledValue("Keyboard", keyboardEnabled ? "Added" : "Not added")
                labeledValue("PiP", pip.isSupported ? "Supported" : "Unavailable")
            }
            .padding(.top, 4)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.white)
        )
        .accessibilityIdentifier("status-card")
    }

    private var howItWorks: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("HOW THIS DEMO WORKS")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 6) {
                Text("1. A video-call PiP session starts with the guide as its content view.")
                Text("2. iOS composites that view into the floating window over Settings.")
                Text("3. Settings opens while the card stays floating on top.")
                Text("4. Add “Flow Guide” under Keyboards, then Allow Full Access.")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
        .padding(.top, 4)
    }

    private var statusTitle: String {
        switch pip.status {
        case .idle: "Ready"
        case .preparing: "Starting floating guide…"
        case .active: "Guide is floating"
        case .failed: "Could not start PiP"
        case .unsupported: "PiP unavailable"
        }
    }

    private var statusDetail: String {
        if keyboardEnabled {
            return "The demo keyboard is enabled. Switch to it with the globe key in any text field."
        }
        switch pip.status {
        case .active:
            return "Leave this app — the dark card should stay on screen over Settings. Follow the four steps, then come back."
        case .failed, .unsupported:
            return "Use the in-app walkthrough to try the same card over a Settings replica."
        default:
            return "Start the floating guide, then add the Flow Guide keyboard in Settings."
        }
    }

    private var statusColor: Color {
        switch pip.status {
        case .active: .green
        case .preparing: .orange
        case .failed, .unsupported: .red
        case .idle: keyboardEnabled ? .green : .gray
        }
    }

    private func labeledValue(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title.uppercased())
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline.weight(.medium))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func label(_ title: String, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .font(.headline)
            .frame(maxWidth: .infinity)
    }
}

private struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.vertical, 14)
            .foregroundStyle(.white)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.accentColor.opacity(configuration.isPressed ? 0.75 : 1))
            )
    }
}

private struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.vertical, 14)
            .foregroundStyle(Color.accentColor)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Color.black.opacity(0.06), lineWidth: 1)
                    )
                    .opacity(configuration.isPressed ? 0.7 : 1)
            )
    }
}

#Preview {
    ContentView()
        .environmentObject(PipGuideController())
}
