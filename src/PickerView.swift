import Combine
import SwiftUI

final class PickerModel: ObservableObject {
    @Published var selection: Choice = .native
    @Published var status: String?
    @Published var error: String?
    @Published var controllerConnected = false
    var onFinish: () -> Void = {}

    var busy: Bool { status != nil }

    func handle(_ action: PickerAction) {
        guard !busy else { return }
        if error != nil {
            error = nil
            return
        }
        switch action {
        case .left: selection = .native
        case .right: selection = .crossover
        case .confirm: launch()
        case .cancel: onFinish()
        }
    }

    func choose(_ choice: Choice) {
        guard !busy else { return }
        error = nil
        selection = choice
        launch()
    }

    private func launch() {
        let choice = selection
        status = "One moment…"
        DispatchQueue.global(qos: .userInitiated).async {
            var message: String?
            do {
                try Launcher.open(choice) { text in DispatchQueue.main.async { self.status = text } }
            } catch {
                message = (error as? LaunchError)?.message ?? error.localizedDescription
            }
            DispatchQueue.main.async {
                self.status = nil
                if let message { self.error = message } else { self.onFinish() }
            }
        }
    }
}

struct PickerView: View {
    @ObservedObject var model: PickerModel

    var body: some View {
        VStack(spacing: 34) {
            Text("Which Steam?")
                .font(.system(size: 38, weight: .bold, design: .rounded))
            HStack(spacing: 56) {
                card(.native, "Native", "Steam for Mac") { NativeIcon() }
                card(.crossover, "CrossOver", "Windows games") { CrossOverIcon() }
            }
            footer.frame(height: 28)
        }
        .foregroundStyle(.white)
        .frame(width: 860, height: 560)
        .background(LinearGradient(colors: [Color(red: 0.09, green: 0.12, blue: 0.19), Color(red: 0.03, green: 0.04, blue: 0.08)], startPoint: .top, endPoint: .bottom))
        .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous).strokeBorder(.white.opacity(0.14)))
    }

    private func card<Icon: View>(_ choice: Choice, _ title: String, _ subtitle: String, @ViewBuilder icon: () -> Icon) -> some View {
        let selected = model.selection == choice
        let accent: Color = choice == .native ? .cyan : Color(red: 1, green: 0.35, blue: 0.6)
        return Button { model.choose(choice) } label: {
            VStack(spacing: 18) {
                icon()
                    .frame(width: 230, height: 230)
                    .shadow(color: selected ? accent.opacity(0.75) : .clear, radius: 34)
                VStack(spacing: 4) {
                    Text(title).font(.system(size: 26, weight: .semibold, design: .rounded))
                    Text(subtitle).font(.system(size: 16)).opacity(0.65)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .focusable(false)
        .accessibilityLabel(title)
        .scaleEffect(selected ? 1.06 : 0.9)
        .opacity(selected ? 1 : 0.5)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selected)
        .onHover { if $0, !model.busy { model.selection = choice } }
    }

    @ViewBuilder private var footer: some View {
        if let error = model.error {
            Label(error, systemImage: "exclamationmark.triangle.fill").foregroundStyle(.yellow)
        } else if let status = model.status {
            HStack(spacing: 10) {
                ProgressView().controlSize(.small).colorScheme(.dark)
                Text(status)
            }
        } else if model.controllerConnected {
            HStack(spacing: 26) {
                Label("Select", systemImage: "dpad.fill")
                Label("Open", systemImage: "a.circle.fill")
                Label("Close", systemImage: "b.circle.fill")
            }.opacity(0.7)
        } else {
            Text("← →  select     ↩  open     esc  close").opacity(0.6)
        }
    }
}
