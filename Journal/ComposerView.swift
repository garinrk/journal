import SwiftUI

/// The "what do you want to remember today?" writing page.
struct ComposerView: View {
    /// The question shown above the writing line.
    var prompt: LocalizedStringResource = Prompts.outside
    /// Called with the written text when the user taps "commit".
    var onCommit: (String) -> Void = { _ in }

    @State private var text = ""
    @State private var isCursorVisible = true
    @FocusState private var isFocused: Bool

    // Full screen height (unaffected by the keyboard) and where the scroll
    // content begins on screen, used to place the title proportionally.
    @State private var screenHeight: CGFloat = 0
    @State private var contentTopY: CGFloat = 0

    /// The writing column's widest extent. The page is centred on the full
    /// screen, ignoring side insets: on a closed foldable the status bar sits
    /// in a column on one side, and centring inside the remaining space
    /// pushed the prompt visibly off-centre. The cap keeps the column clear
    /// of that status column (and of a landscape notch) while staying wide
    /// enough for the resting prompt to wrap onto two lines.
    private let maxColumnWidth: CGFloat = 320

    // Title sizes scale with Dynamic Type, relative to their base styles.
    @ScaledMetric(relativeTo: .largeTitle) private var restingTitleSize: CGFloat = 34
    @ScaledMetric(relativeTo: .title3) private var writingTitleSize: CGFloat = 20

    /// True once the user has started writing; the title shrinks and moves up
    /// so the prompt stays fully visible while their text grows beneath it.
    private var isWriting: Bool {
        isFocused || !text.isEmpty
    }

    private let restingTopPadding: CGFloat = 240

    /// While writing, the title rises to about a quarter of the way down the
    /// screen (3/4 of the way up), never lower than its resting position.
    private var topPadding: CGFloat {
        guard isWriting else { return restingTopPadding }
        let target = screenHeight * 0.25 - contentTopY
        return min(max(target, 24), restingTopPadding)
    }

    private var canCommit: Bool {
        !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        ZStack {
            Color.paper
                .ignoresSafeArea()
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: {
                    screenHeight = $0
                }

            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: isWriting ? 20 : 32) {
                        Text(prompt)
                            .font(.system(size: isWriting ? writingTitleSize : restingTitleSize))
                            .foregroundStyle(Color.ink.opacity(isWriting ? 0.6 : 1))
                            .multilineTextAlignment(.center)
                            // Always wrap, never truncate with "…".
                            .fixedSize(horizontal: false, vertical: true)

                        // A borderless field so typing appears directly on the page.
                        TextField("", text: $text, axis: .vertical)
                            .textFieldStyle(.plain)
                            .font(.title2)
                            .foregroundStyle(Color.ink)
                            .tint(Color.ink)
                            .multilineTextAlignment(.center)
                            .focused($isFocused)
                            .overlay {
                                // Blinking "_" invites the user to tap and start writing.
                                if !isFocused && text.isEmpty {
                                    Text("_")
                                        .font(.title2)
                                        .foregroundStyle(Color.ink)
                                        .opacity(isCursorVisible ? 1 : 0)
                                        .allowsHitTesting(false)
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture { isFocused = true }

                        Color.clear
                            .frame(height: 1)
                            .id("end")
                    }
                    .frame(maxWidth: maxColumnWidth)
                    .padding(.horizontal, 32)
                    .padding(.top, topPadding)
                    .padding(.bottom, 32)
                    .frame(maxWidth: .infinity)
                }
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: {
                    contentTopY = $0
                }
                .scrollDismissesKeyboard(.interactively)
                .safeAreaInset(edge: .bottom) {
                    if isWriting {
                        commitButton
                            .padding(.bottom, 24)
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                // Lay out across the full width so the column and the commit
                // button are centred on the screen, not beside a side inset.
                .ignoresSafeArea(.container, edges: .horizontal)
                // Tapping empty paper dismisses the keyboard.
                .contentShape(Rectangle())
                .onTapGesture { isFocused = false }
                .onChange(of: text) {
                    // Keep the line being typed in view as the text grows.
                    proxy.scrollTo("end", anchor: .bottom)
                }
            }
        }
        .animation(.smooth(duration: 0.35), value: isWriting)
        .task {
            // Step-blink like a terminal caret (no fade).
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(530))
                isCursorVisible.toggle()
            }
        }
    }

    private var commitButton: some View {
        Button {
            onCommit(text)
            text = ""
            isFocused = false
        } label: {
            Text("commit")
                .font(.title2.weight(.medium))
                .foregroundStyle(Color.paper)
                .padding(.horizontal, 64)
                .padding(.vertical, 20)
                .background(Capsule().fill(Color.ink))
        }
        .buttonStyle(.plain)
        .disabled(!canCommit)
        .opacity(canCommit ? 1 : 0.35)
    }
}

#Preview {
    ComposerView()
        .preferredColorScheme(.light)
}
