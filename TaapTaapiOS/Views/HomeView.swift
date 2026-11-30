import SwiftUI
import TaapTaapCore

private enum HomeSheet: String, Identifiable {
    case settings, addPlayer, switchPlayer, scores
    var id: Self { self }
}

struct HomeView: View {
    @Environment(\.gameTheme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    @ObservedObject var viewModel: HomeViewModel
    var onStartGame: (PlayerProfile, GameMode) -> Void
    @State private var sheet: HomeSheet?
    @State private var mode: GameMode = .classic

    private var player: PlayerProfile? { viewModel.selectedPlayer }
    private var entries: [LeaderboardEntry] {
        viewModel.leaderboard.filter { ($0.mode ?? .classic) == mode }
    }

    var body: some View {
        GeometryReader { geometry in
            let short = geometry.size.height < 510
            let roomy = geometry.size.width >= 620 && !short && !typeSize.isAccessibilitySize
            VStack(alignment: .leading, spacing: short ? 8 : (roomy ? 24 : 16)) {
                HStack {
                    Label("TAAP / TAAP", systemImage: "square.grid.2x2.fill")
                        .font(.system(.headline, design: theme.fontDesign).weight(.black))
                    Spacer()
                    Button { sheet = .settings } label: {
                        Label("Settings", systemImage: "gearshape.fill").frame(minHeight: 44)
                    }
                    .accessibilityIdentifier("home.settings")
                }
                if !short && !typeSize.isAccessibilitySize {
                    Text("Game mode").font(.system(.largeTitle, design: theme.fontDesign).weight(.black))
                }
                if typeSize.isAccessibilitySize {
                    Picker("Game mode", selection: $mode) {
                        ForEach(GameMode.allCases) { Text($0.title).tag($0) }
                    }.pickerStyle(.menu)
                } else {
                    modeCards(roomy: roomy, short: short)
                }
                playerPanel(short: short)
                Button {
                    if let player { onStartGame(player, mode) }
                } label: {
                    HStack { Text("Play \(mode.title)"); Spacer(); Image(systemName: "play.fill") }
                }
                .buttonStyle(ArcadeButtonStyle())
                .disabled(player == nil)
                .opacity(player == nil ? 0.45 : 1)
                .accessibilityIdentifier("game.start")

                Button { sheet = .scores } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "trophy.fill").foregroundStyle(theme.accent)
                        Text("\(mode.title) leaderboard").font(.headline)
                        Spacer()
                        if let best = entries.first, roomy {
                            Text(best.score.formatted()).font(.headline.monospacedDigit())
                        }
                        Image(systemName: "chevron.right").font(.caption.bold())
                    }
                    .padding(.horizontal, 16).frame(minHeight: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain).accessibilityIdentifier("home.scores")
                Spacer(minLength: 0)
            }
            .buttonStyle(.plain)
            .padding(short ? 8 : (roomy ? 32 : 16))
            .frame(maxWidth: 920)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .background(ArcadeBackdrop())
        .sheet(item: $sheet) { destination in
            switch destination {
            case .settings:
                SettingsView()
            case .addPlayer:
                CreatePlayerView { name, color in
                    viewModel.createPlayer(name: name, tileColor: color)
                }
            case .switchPlayer:
                sheetContent("Switch player") {
                    ForEach(viewModel.players) { candidate in
                        Button {
                            viewModel.selectPlayer(candidate)
                            sheet = nil
                        } label: {
                            HStack {
                                Image(systemName: "person.crop.circle.fill").foregroundStyle(candidate.tileColor.primaryColor)
                                Text(candidate.name)
                                Spacer()
                                if candidate.id == player?.id { Image(systemName: "checkmark") }
                            }.frame(minHeight: 44).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("switch.\(candidate.name)")
                        .accessibilityAddTraits(candidate.id == player?.id ? .isSelected : [])
                    }
                }
            case .scores:
                sheetContent("\(mode.title) leaderboard") { LeaderboardView(entries: entries) }
            }
        }
    }

    private func modeCards(roomy: Bool, short: Bool) -> some View {
        HStack(spacing: roomy ? 14 : 7) {
            ForEach(GameMode.allCases) { candidate in
                let selected = candidate == mode
                Button { mode = candidate } label: {
                    VStack(alignment: .leading, spacing: roomy ? 20 : 5) {
                        HStack {
                            Image(systemName: candidate.symbol)
                                .font(roomy ? .title : .headline)
                            Spacer()
                            if selected { Image(systemName: "checkmark.circle.fill").font(.caption) }
                        }
                        VStack(alignment: .leading, spacing: 4) {
                            Text(candidate.title)
                                .font(.system(roomy ? .title : .headline, design: theme.fontDesign).bold())
                            if roomy {
                                Text(modeDetail(candidate)).font(.subheadline)
                            }
                        }
                    }
                    .padding(roomy ? 20 : (short ? 6 : 12))
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .foregroundStyle(selected ? theme.buttonInk : theme.ink)
                    .background(selected ? theme.accent : theme.panel, in: RoundedRectangle(cornerRadius: theme.corner))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(candidate.title), \(candidate.subtitle)")
                .accessibilityAddTraits(selected ? .isSelected : [])
                .accessibilityIdentifier("mode.\(candidate.rawValue)")
            }
        }
        .frame(height: roomy ? 170 : (short ? 54 : 82))
    }

    private func modeDetail(_ mode: GameMode) -> String {
        switch mode {
        case .classic: "Three lives"
        case .rush: "60 seconds"
        case .zen: "Unlimited practice"
        }
    }

    private func playerPanel(short: Bool) -> some View {
        let layout = short ? AnyLayout(HStackLayout(spacing: 14)) : AnyLayout(VStackLayout(alignment: .leading, spacing: 16))
        return layout {
            HStack(spacing: 12) {
                Image(systemName: "person.crop.circle.fill")
                    .font(.title).foregroundStyle(player?.tileColor.primaryColor ?? theme.muted)
                VStack(alignment: .leading, spacing: 3) {
                    Text("Current player").font(.caption).foregroundStyle(theme.muted)
                    Text(player?.name ?? "Choose a player")
                        .font(.system(.title3, design: theme.fontDesign).bold()).lineLimit(1)
                        .accessibilityIdentifier("player.current")
                }
                Spacer(minLength: 0)
            }
            HStack(spacing: 10) {
                Button { sheet = .addPlayer } label: {
                    Label("Add player", systemImage: "person.badge.plus")
                }
                .accessibilityIdentifier("player.add")
                if viewModel.players.count > 1 {
                    Button { sheet = .switchPlayer } label: {
                        Label("Switch player", systemImage: "arrow.left.arrow.right")
                    }
                    .accessibilityIdentifier("player.switch")
                }
            }
            .buttonStyle(PlayerActionStyle())
        }
        .padding(short ? 8 : 18)
        .background(theme.panel, in: RoundedRectangle(cornerRadius: theme.corner))
    }

    private func sheetContent<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        NavigationStack {
            ScrollView { VStack(alignment: .leading, spacing: 16, content: content).padding(24) }
                .navigationTitle(title)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { sheet = nil } } }
        }
        .presentationDetents([.medium, .large])
    }
}

private struct PlayerActionStyle: ButtonStyle {
    @Environment(\.gameTheme) private var theme
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.subheadline.bold())
            .padding(.horizontal, 14).frame(minHeight: 44)
            .background(theme.accent.opacity(configuration.isPressed ? 0.22 : 0.1), in: Capsule())
            .foregroundStyle(theme.accent)
    }
}
