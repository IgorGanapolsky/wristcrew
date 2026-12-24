import SwiftUI

/// Does swiping a glass row in a list that can't scroll show Delete? `--interactive` and `--scrolls` change one thing each.
@main struct SwipeCheckApp: App {
    var body: some Scene { WindowGroup { Rows() } }
}

struct Rows: View {
    @State private var items = ["First row", "Second row", "Third row"]
    @State private var asking = false
    private let args = ProcessInfo.processInfo.arguments
    var body: some View {
        VStack {
            Spacer()
            List {
                HStack {
                    Text("Recent").font(.caption)
                    Spacer()
                    Button("Clear") { asking = true }.font(.caption).buttonStyle(.plain)
                }
                .frame(height: 26, alignment: .bottomLeading)
                .listRowInsets(EdgeInsets()).listRowBackground(Color.clear).listRowSeparator(.hidden)
                ForEach(items, id: \.self) { t in
                    row(t)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) { items.removeAll { $0 == t } } label: { Label("Delete", systemImage: "trash") }
                        }
                        .contextMenu { Button(role: .destructive) { items.removeAll { $0 == t } } label: { Label("Delete", systemImage: "trash") } }
                }
            }
            .listStyle(.plain).scrollContentBackground(.hidden).scrollDisabled(!args.contains("--scrolls"))
            .environment(\.defaultMinListRowHeight, 10).contentMargins(.vertical, 0, for: .scrollContent)
            .frame(height: 3 * 50 + 26)
            .confirmationDialog("Clear your recent questions?", isPresented: $asking, titleVisibility: .visible) {
                Button("Clear Recent", role: .destructive) { items = [] }
            }
        }.padding()
    }
    @ViewBuilder private func row(_ t: String) -> some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        let b = Button {} label: { HStack { Text(t).lineLimit(1); Spacer(minLength: 0) }.padding(.horizontal, 14).frame(height: 44) }.buttonStyle(.plain)
        Group {
            if args.contains("--interactive") { b.glassEffect(.regular.interactive(), in: shape) } else { b.glassEffect(.regular, in: shape) }
        }
        .frame(height: 50).listRowInsets(EdgeInsets()).listRowBackground(Color.clear).listRowSeparator(.hidden)
    }
}
