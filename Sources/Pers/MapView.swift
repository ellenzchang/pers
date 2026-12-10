import SwiftUI

enum Page: CaseIterable {
    case sessions, apiTester, keybindings, settings

    var title: String {
        switch self {
        case .sessions: "Claude sessions"
        case .apiTester: "API tester"
        case .keybindings: "Keybindings & shortcuts"
        case .settings: "Settings"
        }
    }
}

struct MapView: View {
    @EnvironmentObject var store: AppStore
    @ViewState private var selected = Page.sessions
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: -8) {
            NamePlate(name: "MAP", color: Theme.gold, shadowColor: Theme.ocean)
                .padding(.horizontal, 18)
                .zIndex(1)
            VStack(alignment: .leading, spacing: 10) {
                ForEach(Array(Page.allCases.enumerated()), id: \.element) { index, page in
                    Button { open(page) } label: { row(page, number: index + 1) }
                        .buttonStyle(.plain)
                }
            }
            .padding(.top, 6)
            .padding(.bottom, 18)
            .panel(accent: Theme.gold, padding: 18, opacity: 1)
            .overlay(alignment: .bottomTrailing) {
                KeyHints(hints: [(KeyAction.label(.down, .up), "select"), ("1-\(Page.allCases.count)", "open"), (KeyAction.select.label, "go"), (KeyAction.label(.back, .map), "back")])
                    .padding(.horizontal, 10)
                    .background(Slant(amount: 6).fill(Theme.deep.opacity(0.9)))
                    .padding(.trailing, 18)
                    .offset(y: 10)
            }
        }
        .frame(width: 380)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .focusable()
        .focused($focused)
        .focusEffectDisabled()
        .onKeyPress(phases: [.down, .repeat], action: handle)
        .onAppear {
            selected = store.page
            focused = true
        }
    }

    private func row(_ page: Page, number: Int) -> some View {
        let active = page == selected
        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(active ? "▶" : "○")
                .foregroundStyle(active ? Theme.gold : Theme.dim)
                .frame(width: 14)
            Text("\(number)").font(Theme.ui(11, weight: .bold)).foregroundStyle(active ? Theme.gold : Theme.dim)
            Text(page.title).foregroundStyle(active ? Theme.gold : Theme.ice)
            if page == .keybindings {
                Text(Keymap.shared.preset.title.uppercased()).font(Theme.ui(11, weight: .bold)).foregroundStyle(Theme.dim)
            }
        }
        .font(Theme.body)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .activeShift(active, offset: 0)
    }

    private func handle(_ press: KeyPress) -> KeyPress.Result {
        let pages = Page.allCases
        let index = pages.firstIndex(of: selected) ?? 0
        if press.phase == .down, press.modifiers.isEmpty, let number = Int(press.characters), pages.indices.contains(number - 1) {
            open(pages[number - 1])
            return .handled
        }
        switch press.action(in: .navigation) {
        case .back: store.showingMap = false
        case .down: selected = pages[min(index + 1, pages.count - 1)]
        case .up: selected = pages[max(index - 1, 0)]
        case .select where press.phase == .down: open(selected)
        default: return .ignored
        }
        return .handled
    }

    private func open(_ page: Page) {
        store.page = page
        store.showingMap = false
    }
}
