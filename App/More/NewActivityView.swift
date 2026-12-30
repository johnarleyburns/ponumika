import SwiftUI
import PonumikaCore

/// New activity, as in the prototype: name, category, usual length, open-ended,
/// and which scene it "looks like".
struct NewActivityView: View {
    let store: CustomActivityStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var category: ActivityGroup = .exercise
    @State private var minutes = 30
    @State private var openEnded = false
    @State private var figureID = "yoga"

    private static let categories: [(ActivityGroup, String)] =
        [(.exercise, "Exercise"), (.home, "Home"), (.focus, "Focus"), (.onTheGoAndRest, "Rest")]

    private var canSave: Bool {
        CustomActivity.make(id: "x", name: name, category: category, minutes: minutes,
                            openEnded: openEnded, figureID: figureID) != nil
    }

    var body: some View {
        withTokens { tk in
            NavigationStack {
                ScrollView {
                    VStack(alignment: .leading, spacing: Space.s4) {
                        heading("Name", tk)
                        TextField("Judo, Tai chi, Painting class", text: $name)
                            .font(tk.body)
                            .padding(Space.s3)
                            .frame(minHeight: tk.tapTarget)
                            .background(Color(.secondarySystemGroupedBackground),
                                        in: RoundedRectangle(cornerRadius: tk.controlRadius, style: .continuous))
                        heading("Category", tk)
                        Picker("Category", selection: $category) {
                            ForEach(Self.categories, id: \.0) { Text($0.1).tag($0.0) }
                        }
                        .pickerStyle(.segmented)
                        heading("Usual length", tk)
                        HStack(spacing: Space.s2) {
                            ForEach([15, 30, 45, 60], id: \.self) { m in
                                Button { minutes = m } label: {
                                    Text("\(m)").font(tk.bodyStrong)
                                        .frame(maxWidth: .infinity, minHeight: tk.tapTarget)
                                }
                                .buttonStyle(.glass)
                                .tint(minutes == m ? tk.accent : nil)
                                .accessibilityAddTraits(minutes == m ? .isSelected : [])
                                .accessibilityLabel("\(m) minutes")
                            }
                        }
                        HStack {
                            Text("Custom").font(tk.body).foregroundStyle(.secondary)
                            TextField("min", value: $minutes, format: .number)
                                .keyboardType(.numberPad)
                                .font(tk.body)
                                .padding(Space.s3)
                                .frame(minHeight: tk.tapTarget)
                                .background(Color(.secondarySystemGroupedBackground),
                                            in: RoundedRectangle(cornerRadius: tk.controlRadius, style: .continuous))
                            Text("min").font(tk.caption).foregroundStyle(.secondary)
                        }
                        Toggle("Open-ended, count elapsed time", isOn: $openEnded)
                            .font(tk.body)
                            .padding(.horizontal, Space.s4)
                            .frame(minHeight: tk.ctaHeight)
                            .background(Color(.secondarySystemGroupedBackground),
                                        in: RoundedRectangle(cornerRadius: tk.cardRadius, style: .continuous))
                        heading("Looks like", tk)
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Space.s2), count: 4),
                                  spacing: Space.s2) {
                            ForEach(ActivityCatalog.all) { e in scene(e, tk) }
                        }
                        Text("Ponumika has no tips for your own activities. It only shows tips it can source.")
                            .font(tk.caption).foregroundStyle(.secondary)
                    }
                    .padding(Space.s4)
                    .frame(maxWidth: tk.contentWidth)
                    .frame(maxWidth: .infinity)
                }
                .background(Color(.systemGroupedBackground).ignoresSafeArea())
                .navigationTitle("New activity")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) { Button("Done", action: save).disabled(!canSave) }
                }
            }
        }
    }

    private func heading(_ text: String, _ tk: Tokens) -> some View {
        Text(text.uppercased()).font(tk.captionStrong).foregroundStyle(.secondary)
            .accessibilityAddTraits(.isHeader)
    }

    private func scene(_ e: CatalogEntry, _ tk: Tokens) -> some View {
        let on = figureID == e.id
        return Button { figureID = e.id } label: {
            ZStack(alignment: .bottom) {
                tk.gradient(for: e)
                ActivityFigure(id: e.id).padding(Space.s1).padding(.bottom, Space.s3)
                Text(e.name).font(tk.caption).foregroundStyle(tk.onGradient).lineLimit(1)
                    .minimumScaleFactor(0.6).padding(.bottom, 2)
            }
            .aspectRatio(1, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: tk.controlRadius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: tk.controlRadius, style: .continuous)
                .stroke(on ? tk.accent : Color.clear, lineWidth: on ? Space.s1 / 2 + 1 : 0))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(e.name)
        .accessibilityAddTraits(on ? .isSelected : [])
    }

    private func save() {
        guard let a = CustomActivity.make(id: "c_" + UUID().uuidString.prefix(8).lowercased(), name: name,
                                          category: category, minutes: minutes, openEnded: openEnded,
                                          figureID: figureID) else { return }
        store.add(a)
        dismiss()
    }
}
