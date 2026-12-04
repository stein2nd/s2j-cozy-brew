import CozyBrewService
import SwiftUI

struct WorkspacePackageSearchBar: View {
    @Binding var text: String
    var onSubmit: (() -> Void)?

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField(CozyBrewL10n.searchPlaceholder, text: $text)
                .textFieldStyle(.roundedBorder)
                .onSubmit { onSubmit?() }
                .accessibilityLabel(CozyBrewL10n.a11ySearchField)
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(NSColor.controlBackgroundColor))
        .accessibilityIdentifier("WorkspacePackageSearchBar")
    }
}

/// Formulae / Casks の先頭文字ページ選択
struct CatalogPageRangeBar: View {
    @Binding var selection: CatalogPageRange
    let countForRange: (CatalogPageRange) -> Int

    private static let chipColumns = [
        GridItem(.adaptive(minimum: 112, maximum: 320), spacing: 8, alignment: .leading),
    ]

    var body: some View {
        LazyVGrid(columns: Self.chipColumns, alignment: .leading, spacing: 8) {
            ForEach(CatalogPageRange.allCases) { range in
                rangeChip(for: range)
                    .fixedSize(horizontal: true, vertical: false)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .background(Color(NSColor.windowBackgroundColor))
    }

    private func rangeChip(for range: CatalogPageRange) -> some View {
        Button {
            selection = range
        } label: {
            let count = countForRange(range)
            Text(count > 0 ? "\(range.rawValue) (\(count.formatted()))" : range.rawValue)
                .font(.subheadline)
                .fontWeight(selection == range ? .semibold : .regular)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    selection == range
                        ? Color.accentColor.opacity(0.2)
                        : Color(NSColor.controlBackgroundColor)
                )
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}
