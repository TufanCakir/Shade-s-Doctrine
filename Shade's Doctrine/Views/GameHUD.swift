import SwiftUI

struct GameHUD: View {
    let theme: DoctrineTheme
    let gameState: DoctrineGameState
    let scene: DoctrineStealthScene?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack {
            header
            VStack(spacing: 5) {
                meter("Leben", value: gameState.health, color: .red)
                meter("Ausdauer", value: gameState.stamina, color: .yellow)
            }
            .padding(10)
            .background(theme.background.opacity(0.85))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            if let banner = gameState.actionFeedback {
                bannerView(banner)
            }
            Spacer()
            controls
        }
    }

    private func meter(_ title: LocalizedStringKey, value: Int, color: Color)
        -> some View
    {
        HStack {
            Text(title)
                .frame(width: 65, alignment: .leading)
            ProgressView(value: Double(value), total: 100)
                .tint(color)
                .frame(width: 100)
            Text(value, format: .number)
                .frame(width: 28, alignment: .trailing)
        }
        .font(.caption.bold().monospacedDigit())
        .foregroundStyle(theme.primaryText)
    }

    private var header: some View {
        HStack(spacing: 10) {
            Button {
                dismiss()
            } label: {
                Label("MENÜ", systemImage: "chevron.left")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(2)
                    .foregroundColor(theme.primaryText)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(theme.background.opacity(0.82))
                    .overlay(Rectangle().stroke(theme.border, lineWidth: 1))
            }
            .buttonStyle(.plain)

            Spacer()

            let alert = gameState.isDetected || gameState.inLight
            Text(gameState.statusText)
                .font(.system(size: 11, weight: .bold))
                .tracking(2.5)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    alert
                        ? theme.accent.opacity(0.92)
                        : theme.background.opacity(0.82)
                )
                .foregroundColor(alert ? theme.background : theme.primaryText)
                .overlay(
                    Rectangle().stroke(
                        alert ? theme.accent : theme.border,
                        lineWidth: 1
                    )
                )
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }

    private func bannerView(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11, weight: .semibold))
            .tracking(2)
            .foregroundColor(theme.primaryText)
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(theme.background.opacity(0.88))
            .overlay(
                Rectangle().stroke(theme.accent.opacity(0.75), lineWidth: 1)
            )
            .padding(.top, 6)
    }

    private var controls: some View {
        HStack(alignment: .bottom) {
            VStack(spacing: 8) {
                VirtualJoystickView(theme: theme) { vector in
                    scene?.setJoystickInput(vector)
                }
            }

            Spacer()

            VStack(spacing: 10) {
                Button {
                    scene?.attack()
                } label: {
                    Text("ANGRIFF")
                        .font(.caption.bold())
                        .tracking(2)
                        .frame(width: 112, height: 48)
                        .foregroundStyle(theme.background)
                        .background(theme.primaryText)
                }
                .disabled(
                    gameState.stamina < 20 || gameState.health == 0
                        || gameState.levelCompleted
                )
                Button {
                    scene?.triggerCounter()
                } label: {
                    Text("KONTER")
                        .font(.system(size: 12, weight: .black))
                        .tracking(2.5)
                        .foregroundColor(
                            gameState.canCounter
                                ? theme.background
                                : theme.primaryText.opacity(0.4)
                        )
                        .frame(width: 112, height: 48)
                        .background(
                            gameState.canCounter
                                ? theme.accent : theme.background.opacity(0.82)
                        )
                        .overlay(
                            Rectangle().stroke(
                                gameState.canCounter
                                    ? theme.accent : theme.border,
                                lineWidth: 1
                            )
                        )
                }
                .buttonStyle(.plain)
                .disabled(!gameState.canCounter)

                Button {
                    gameState.actionFeedback = nil
                    scene?.resetScene()
                } label: {
                    Text("RESET")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(2)
                        .foregroundColor(theme.primaryText)
                        .frame(width: 112, height: 38)
                        .background(theme.background.opacity(0.82))
                        .overlay(Rectangle().stroke(theme.border, lineWidth: 1))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 28)
    }
}
