import SwiftUI

struct MockKeyboardSettingsView: View {
    @EnvironmentObject private var pip: PipGuideController
    @Environment(\.dismiss) private var dismiss

    @State private var keyboardsExpanded = false
    @State private var showKeyboardDetail = true
    @State private var allowFullAccess = false
    @State private var showAllowAlert = false
    @State private var allowedOnPopup = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            settingsChrome

            GuideCardView(currentStep: pip.currentStep, compact: true)
                .frame(maxWidth: 320, alignment: .leading)
                .padding(.leading, 16)
                .padding(.trailing, 56)
                .padding(.top, 52)
                .allowsHitTesting(false)
                .shadow(color: .black.opacity(0.22), radius: 16, y: 6)
        }
        .background(Color(red: 0.95, green: 0.95, blue: 0.97).ignoresSafeArea())
        .alert("Allow Full Access", isPresented: $showAllowAlert) {
            Button("Don't Allow", role: .cancel) {}
            Button("Allow") {
                allowedOnPopup = true
                allowFullAccess = true
                pip.currentStep = .goBack
            }
        } message: {
            Text("Full Access lets this keyboard access data you type. This demo does not send anything off the device.")
        }
        .navigationBarHidden(true)
        .accessibilityIdentifier("mock-settings")
        .onAppear {
            if showKeyboardDetail, pip.currentStep == .keyboards {
                pip.currentStep = .fullAccess
            }
        }
    }

    private var settingsChrome: some View {
        VStack(spacing: 0) {
            mockStatusBar
            content
            Spacer()
        }
    }

    private var mockStatusBar: some View {
        HStack {
            Button {
                handleBack()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                    Text("Flow Guide")
                }
            }
            .accessibilityIdentifier("mock-back")
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 6)
        .foregroundStyle(.blue)
        .background(Color(red: 0.95, green: 0.95, blue: 0.97).opacity(0.92))
    }

    @ViewBuilder
    private var content: some View {
        if showKeyboardDetail {
            keyboardDetail
        } else {
            keyboardsList
        }
    }

    private var keyboardsList: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("KEYBOARDS")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 32)
                .padding(.top, 18)

            VStack(spacing: 0) {
                row(title: "English (US)")
                Divider().padding(.leading, 16)
                Button {
                    keyboardsExpanded = true
                    pip.currentStep = .fullAccess
                    showKeyboardDetail = true
                } label: {
                    HStack {
                        Text("Keyboards")
                            .foregroundStyle(.primary)
                        Spacer()
                        Text("2")
                            .foregroundStyle(.secondary)
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                .accessibilityIdentifier("mock-keyboards-row")
                Divider().padding(.leading, 16)
                HStack {
                    Text("Allow Full Access")
                    Spacer()
                    Toggle("", isOn: $allowFullAccess)
                        .labelsHidden()
                        .disabled(true)
                        .opacity(0.45)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white)
            )
            .padding(.horizontal, 16)

            privacyFooter
        }
    }

    private var keyboardDetail: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("FLOW GUIDE")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 32)
                .padding(.top, 18)

            VStack(spacing: 0) {
                HStack {
                    Text("Allow Full Access")
                    Spacer()
                    Toggle("", isOn: Binding(
                        get: { allowFullAccess },
                        set: { newValue in
                            if newValue && !allowedOnPopup {
                                showAllowAlert = true
                                pip.currentStep = .allowPopup
                            } else {
                                allowFullAccess = newValue
                                if newValue {
                                    pip.currentStep = .goBack
                                }
                            }
                        }
                    ))
                    .labelsHidden()
                    .tint(.green)
                    .accessibilityIdentifier("mock-full-access-toggle")
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
            }
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white)
            )
            .padding(.horizontal, 16)

            privacyFooter
        }
    }

    private var privacyFooter: some View {
        (Text("When using one of these keyboards, the keyboard can access all the data you type. ")
            .foregroundStyle(.secondary)
        + Text("About Third-Party Keyboards & Privacy...")
            .foregroundStyle(.blue))
        .font(.footnote)
        .padding(.horizontal, 32)
        .padding(.top, 8)
    }

    private func row(title: String) -> some View {
        HStack {
            Text(title)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    private func handleBack() {
        if showKeyboardDetail {
            showKeyboardDetail = false
            if allowedOnPopup {
                pip.currentStep = .goBack
            }
            return
        }
        dismiss()
    }
}
