import SwiftUI
import UIKit

// MARK: - Book

/// A pocket memo book modeled on the classic Field Notes.
///
/// Closed phone: the kraft cover; tap it to turn to the first page.
/// Open phone: the inside cover on the left, the first ruled page on the right.
struct FieldNotesBookView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var isShowingFirstPage = false

    var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                HStack(spacing: 0) {
                    InsideCoverView()
                        .overlay(alignment: .trailing) { GutterShadow(edge: .trailing) }
                    LinedPageView()
                        .overlay(alignment: .leading) { GutterShadow(edge: .leading) }
                }
            } else if isShowingFirstPage {
                LinedPageView()
                    .overlay(alignment: .topTrailing) {
                        Button("Close Book", systemImage: "book.closed") {
                            withAnimation(.smooth) { isShowingFirstPage = false }
                        }
                        .labelStyle(.iconOnly)
                        .foregroundStyle(Color.kraftInk)
                        .padding()
                    }
                    .transition(.move(edge: .trailing))
            } else {
                CoverView()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation(.smooth) { isShowingFirstPage = true }
                    }
                    .accessibilityAddTraits(.isButton)
                    .accessibilityHint("Opens to the first page")
                    .transition(.move(edge: .leading))
            }
        }
        .preferredColorScheme(.light)
    }
}

// MARK: - Cover

/// The brown kraft front cover.
struct CoverView: View {
    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 6) {
                Text(verbatim: "FIELD NOTES")
                    .font(.custom("Futura-CondensedExtraBold", fixedSize: 72))
                    .kerning(1)
                Text("48-PAGE MEMO BOOK")
                    .font(.fieldNotes(14))
                    .kerning(3)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.4)

            Spacer()
            Spacer()

            Text("“I’M NOT WRITING IT DOWN TO REMEMBER IT LATER, I’M WRITING IT DOWN TO REMEMBER IT NOW.”")
                .font(.fieldNotes(10))
                .kerning(0.6)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
        }
        .foregroundStyle(Color.kraftInk)
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background { KraftBackground() }
        .overlay(alignment: .leading) { Staples() }
    }
}

/// Two staples along the spine.
private struct Staples: View {
    var body: some View {
        VStack {
            Spacer()
            staple
            Spacer()
            Spacer()
            staple
            Spacer()
        }
        .padding(.leading, 10)
        .accessibilityHidden(true)
    }

    private var staple: some View {
        Capsule()
            .fill(LinearGradient(colors: [.white.opacity(0.9), .gray], startPoint: .leading, endPoint: .trailing))
            .frame(width: 3, height: 44)
            .shadow(color: .black.opacity(0.3), radius: 0.5, x: 0.5, y: 0.5)
    }
}

/// Kraft color with a soft vignette so it reads as card stock rather than flat fill.
private struct KraftBackground: View {
    var body: some View {
        Color.kraft
            .overlay {
                RadialGradient(
                    colors: [.white.opacity(0.08), .black.opacity(0.12)],
                    center: .center,
                    startRadius: 50,
                    endRadius: 600
                )
            }
            .ignoresSafeArea()
    }
}

// MARK: - Inside cover

/// The printed form on the inside front cover.
///
/// Like real print, the form is laid out once at a fixed size and then scaled
/// to fit the page, so it keeps its proportions on any screen.
struct InsideCoverView: View {
    private let printSize = CGSize(width: 300, height: 470)

    var body: some View {
        GeometryReader { proxy in
            let scale = min(proxy.size.width / printSize.width, proxy.size.height / printSize.height)
            form
                .frame(width: printSize.width, height: printSize.height)
                .scaleEffect(scale)
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .foregroundStyle(Color.kraftInk)
        .padding(.horizontal, 24)
        .padding(.vertical, 20)
        .background { KraftBackground() }
    }

    private var form: some View {
        VStack(spacing: 12) {
            FormBox(title: "THIS FIELD NOTES MEMO BOOK IS PROPERTY OF:") {
                DottedRule()
                    .padding(.top, 14)
            }

            FormBox(title: "PERTINENT COORDINATES:") {
                VStack(spacing: 0) {
                    ForEach(0..<5, id: \.self) { _ in
                        DottedRule()
                            .frame(maxHeight: .infinity, alignment: .bottom)
                    }
                }
                .frame(maxHeight: .infinity)
            }
            .frame(maxHeight: .infinity)

            FormBox(title: "FOR INTERNAL RECORDS:") {
                VStack(spacing: 4) {
                    RecordRow(dateLabel: "Start Date:")
                    RecordRow(dateLabel: "Completion Date:")
                }
            }

            FormBox(title: "IN THE EVENT OF MISPLACEMENT:") {
                VStack(alignment: .leading, spacing: 4) {
                    Text("IF FOUND, PLEASE CONTACT:")
                        .font(.fieldNotes(9))
                    Text("Email Address")
                        .font(.fieldNotes(6))
                        .padding(.top, 2)
                    HStack(alignment: .lastTextBaseline, spacing: 4) {
                        DottedRule()
                        Text(verbatim: "@").font(.fieldNotes(11))
                        DottedRule()
                    }
                    RewardLine()
                        .padding(.top, 8)
                }
            }

            Text(verbatim: "fieldnotesbrand.com")
                .font(.fieldNotes(8))
        }
    }
}

/// A ruled box with a centered heading, as printed on the inside cover.
private struct FormBox<Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.fieldNotes(9))
                .kerning(0.6)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            content
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity)
        .overlay {
            Rectangle().strokeBorder(Color.kraftInk, lineWidth: 1.5)
        }
    }
}

/// "Start Date: __-__-20__ / Location: ......"
private struct RecordRow: View {
    let dateLabel: LocalizedStringKey

    var body: some View {
        HStack(alignment: .lastTextBaseline, spacing: 6) {
            VStack(alignment: .leading, spacing: 2) {
                Text(dateLabel).font(.fieldNotes(6))
                HStack(alignment: .lastTextBaseline, spacing: 2) {
                    DottedRule().frame(width: 18)
                    Text(verbatim: "-")
                    DottedRule().frame(width: 18)
                    Text(verbatim: "-20")
                    DottedRule().frame(width: 18)
                }
                .font(.fieldNotes(11))
            }
            .fixedSize()

            Text(verbatim: "/").font(.fieldNotes(14))

            VStack(alignment: .leading, spacing: 2) {
                Text("Location:").font(.fieldNotes(6))
                DottedRule().padding(.top, 10)
            }
        }
    }
}

/// "— HENCE, THERE ☐ IS ☐ ISN'T A HANDSOME REWARD WAITING. —"
private struct RewardLine: View {
    var body: some View {
        HStack(spacing: 6) {
            HorizontalLine().stroke(lineWidth: 1.5).frame(width: 14, height: 1.5)
            // Text keeps priority over the decorative lines so it isn't truncated.
            Group {
                Text("HENCE, THERE")
                VStack(alignment: .leading, spacing: 2) {
                    Checkbox(label: "IS")
                    Checkbox(label: "ISN’T")
                }
                Text("A HANDSOME REWARD WAITING.")
            }
            .layoutPriority(1)
            HorizontalLine().stroke(lineWidth: 1.5).frame(width: 14, height: 1.5)
        }
        .font(.fieldNotes(7))
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }
}

private struct Checkbox: View {
    let label: LocalizedStringKey

    var body: some View {
        HStack(spacing: 2) {
            Rectangle()
                .strokeBorder(Color.kraftInk, lineWidth: 1)
                .frame(width: 7, height: 7)
            Text(label).font(.fieldNotes(5))
        }
    }
}

/// A fill-in line made of small round dots.
private struct DottedRule: View {
    var body: some View {
        HorizontalLine()
            .stroke(style: StrokeStyle(lineWidth: 1.2, lineCap: .round, dash: [0.1, 3.5]))
            .frame(height: 1.2)
            .accessibilityHidden(true)
    }
}

private struct HorizontalLine: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        }
    }
}

/// Darkens a page toward the fold so the open spread reads as a book.
private struct GutterShadow: View {
    let edge: HorizontalEdge

    var body: some View {
        LinearGradient(
            colors: [.black.opacity(0.14), .clear],
            startPoint: edge == .leading ? .leading : .trailing,
            endPoint: edge == .leading ? .trailing : .leading
        )
        .frame(width: 28)
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

// MARK: - Ruled page

/// The first page of the journal: plain ruled paper you can write on.
struct LinedPageView: View {
    @AppStorage("fieldNotes.firstPage") private var text = ""

    private let style = RuledStyle()

    var body: some View {
        RuledTextView(text: $text, style: style)
            .background { RuledLines(style: style) }
            .padding(.horizontal, 24)
            .padding(.vertical, 32)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.notebookPaper.ignoresSafeArea())
    }
}

/// Shared metrics so the drawn rules and the typed text stay aligned.
private struct RuledStyle {
    let lineHeight: CGFloat = 28
    let font = UIFont(name: "AmericanTypewriter", size: 17) ?? .systemFont(ofSize: 17)

    /// Distance from the top of each line to its rule: just under the baseline.
    /// Fixed-height lines place glyphs at the bottom of the line box, so the
    /// baseline sits one descender above the line's bottom edge.
    var ruleOffset: CGFloat { lineHeight + font.descender + 2 }

    var attributes: [NSAttributedString.Key: Any] {
        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = lineHeight
        paragraph.maximumLineHeight = lineHeight
        return [
            .font: font,
            .paragraphStyle: paragraph,
            .foregroundColor: UIColor(Color.ink),
        ]
    }
}

private struct RuledLines: View {
    let style: RuledStyle

    var body: some View {
        Canvas { context, size in
            var y = style.ruleOffset
            while y <= size.height {
                var line = Path()
                line.move(to: CGPoint(x: 0, y: y))
                line.addLine(to: CGPoint(x: size.width, y: y))
                context.stroke(line, with: .color(.ruleLine), lineWidth: 0.75)
                y += style.lineHeight
            }
        }
        .accessibilityHidden(true)
    }
}

/// A non-scrolling text view whose lines match `RuledLines`. Like a real
/// page, it stops accepting text once it's full.
private struct RuledTextView: UIViewRepresentable {
    @Binding var text: String
    let style: RuledStyle

    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.backgroundColor = .clear
        textView.isScrollEnabled = false
        textView.textContainerInset = .zero
        textView.textContainer.lineFragmentPadding = 0
        textView.typingAttributes = style.attributes
        textView.attributedText = NSAttributedString(string: text, attributes: style.attributes)
        textView.tintColor = UIColor(Color.ink)
        textView.delegate = context.coordinator
        textView.accessibilityLabel = String(localized: "Page")
        return textView
    }

    func updateUIView(_ textView: UITextView, context: Context) {
        context.coordinator.parent = self
        if textView.text != text {
            textView.attributedText = NSAttributedString(string: text, attributes: style.attributes)
        }
    }

    func sizeThatFits(_ proposal: ProposedViewSize, uiView: UITextView, context: Context) -> CGSize? {
        // Fill the page rather than hugging the text.
        proposal.replacingUnspecifiedDimensions(by: CGSize(width: 320, height: 480))
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: RuledTextView

        init(parent: RuledTextView) {
            self.parent = parent
        }

        func textViewDidChange(_ textView: UITextView) {
            parent.text = textView.text
        }

        func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText replacement: String) -> Bool {
            let candidate = (textView.text as NSString).replacingCharacters(in: range, with: replacement)
            // A trailing newline starts a line that boundingRect doesn't count.
            let measured = candidate.hasSuffix("\n") ? candidate + " " : candidate
            let height = (measured as NSString).boundingRect(
                with: CGSize(width: textView.bounds.width, height: .greatestFiniteMagnitude),
                options: [.usesLineFragmentOrigin],
                attributes: parent.style.attributes,
                context: nil
            ).height
            return height <= textView.bounds.height
        }
    }
}

// MARK: - Styling

extension Font {
    /// The bold geometric face used for the cover's printed text.
    static func fieldNotes(_ size: CGFloat) -> Font {
        .custom("Futura-Bold", fixedSize: size)
    }
}

#Preview("Closed") {
    FieldNotesBookView()
}

#Preview("Open", traits: .landscapeLeft) {
    FieldNotesBookView()
        .environment(\.horizontalSizeClass, .regular)
}
