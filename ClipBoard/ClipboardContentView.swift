import SwiftUI

struct ClipboardContentView: View {
    @ObservedObject var manager = ClipboardManager.shared
    @State private var hoveredItemId: UUID?
    @State private var showClearConfirm = false
    @State private var copiedItemId: UUID?

    var body: some View {
        VStack(spacing: 0) {
            headerView
            Divider()
            categoryFilterBar
            Divider()
            searchBar

            if manager.filteredItems.isEmpty {
                emptyStateView
            } else {
                clipboardList
            }

            Divider()
            footerView
        }
        .frame(width: 380, height: 500)
        .background(.ultraThinMaterial)
    }

    // MARK: - Header

    private var headerView: some View {
        HStack(spacing: 10) {
            // Brand logo: small rendered icon
            RoundedRectangle(cornerRadius: 5)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.20, green: 0.10, blue: 0.55),
                            Color(red: 0.15, green: 0.75, blue: 0.70)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 22, height: 22)
                .overlay(
                    Image(systemName: "doc.on.clipboard")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                )

            Text("PasteFlow")
                .font(.system(size: 15, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(red: 0.20, green: 0.30, blue: 0.85),
                            Color(red: 0.15, green: 0.70, blue: 0.70)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            Spacer()

            Text("\(manager.items.count) items")
                .font(.caption)
                .foregroundStyle(.secondary)

            Button(action: { showClearConfirm = true }) {
                Image(systemName: "trash")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
            .help("Clear All")
            .alert("Clear History", isPresented: $showClearConfirm) {
                Button("Clear Unpinned", role: .destructive) {
                    withAnimation { manager.clearAll() }
                }
                Button("Clear Everything", role: .destructive) {
                    withAnimation { manager.clearAllIncludingPinned() }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will remove clipboard history. Pinned items can be preserved.")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    // MARK: - Category Filter

    private var categoryFilterBar: some View {
        HStack(spacing: 0) {
            ForEach(filterOptions, id: \.title) { option in
                categoryTab(title: option.title, category: option.category, icon: option.icon)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
    }

    private var filterOptions: [(title: String, category: ClipCategory?, icon: String)] {
        var options: [(title: String, category: ClipCategory?, icon: String)] = [
            ("All", nil, "tray.full")
        ]
        for cat in ClipCategory.allCases {
            options.append((cat.rawValue, cat, cat.icon))
        }
        return options
    }

    private func categoryTab(title: String, category: ClipCategory?, icon: String) -> some View {
        let isSelected = manager.selectedCategory == category

        return Button {
            manager.selectedCategory = category
        } label: {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 13))
                Text(title)
                    .font(.system(size: 9, weight: .medium))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.accentColor.opacity(0.15) : Color.clear)
            )
            .foregroundStyle(isSelected ? Color.accentColor : .secondary)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Search

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 13))
                .foregroundStyle(.tertiary)

            TextField("Search history...", text: $manager.searchText)
                .textFieldStyle(.plain)
                .font(.system(size: 13))

            if !manager.searchText.isEmpty {
                Button(action: { manager.searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.primary.opacity(0.04))
        .cornerRadius(8)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "doc.on.clipboard")
                .font(.system(size: 40))
                .foregroundStyle(.quaternary)
            Text("No items yet")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)
            Text("Copy something to get started")
                .font(.system(size: 12))
                .foregroundStyle(.tertiary)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Clipboard List

    private var clipboardList: some View {
        ScrollView {
            LazyVStack(spacing: 2) {
                ForEach(manager.filteredItems) { item in
                    ClipboardItemRow(
                        item: item,
                        isHovered: hoveredItemId == item.id,
                        isCopied: copiedItemId == item.id,
                        onCopy: {
                            manager.copyToClipboard(item: item)
                            showCopiedBadge(for: item.id)
                        },
                        onPin: { manager.togglePin(item: item) },
                        onDelete: { withAnimation { manager.delete(item: item) } }
                    )
                    .onHover { isHovered in
                        hoveredItemId = isHovered ? item.id : nil
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
        }
    }

    private func showCopiedBadge(for id: UUID) {
        copiedItemId = id
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            if copiedItemId == id {
                copiedItemId = nil
            }
        }
    }

    // MARK: - Footer

    private var footerView: some View {
        HStack(spacing: 4) {
            HStack(spacing: 2) {
                Image(systemName: "command")
                    .font(.system(size: 10))
                Text("Shift V to open")
                    .font(.system(size: 10))
            }

            Spacer()

            Text("Click to copy")
                .font(.system(size: 10))
        }
        .foregroundStyle(.tertiary)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}

// MARK: - Clipboard Item Row

struct ClipboardItemRow: View {
    let item: ClipboardItem
    let isHovered: Bool
    let isCopied: Bool
    let onCopy: () -> Void
    let onPin: () -> Void
    let onDelete: () -> Void

    var body: some View {
        Button(action: onCopy) {
            HStack(spacing: 10) {
                // Category indicator
                RoundedRectangle(cornerRadius: 2)
                    .fill(categoryColor)
                    .frame(width: 3, height: 36)

                // Content
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        if item.isPinned {
                            Image(systemName: "pin.fill")
                                .font(.system(size: 9))
                                .foregroundStyle(.orange)
                        }

                        Image(systemName: item.category.icon)
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)

                        Text(item.content.prefix(100).replacingOccurrences(of: "\n", with: " ↵ "))
                            .font(.system(size: 12))
                            .lineLimit(2)
                            .foregroundStyle(.primary)
                            .truncationMode(.tail)
                    }

                    HStack(spacing: 8) {
                        Text(timeAgoString(from: item.timestamp))
                            .font(.system(size: 10))
                            .foregroundStyle(.tertiary)

                        if let app = item.sourceApp {
                            Text("· \(app)")
                                .font(.system(size: 10))
                                .foregroundStyle(.tertiary)
                        }

                        Text("· \(item.content.count) chars")
                            .font(.system(size: 10))
                            .foregroundStyle(.tertiary)
                    }
                }

                Spacer()

                // "Copied" feedback or action buttons on hover
                if isCopied {
                    Text("Copied!")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.green)
                        .transition(.opacity)
                } else if isHovered {
                    HStack(spacing: 4) {
                        actionButton(icon: item.isPinned ? "pin.slash.fill" : "pin", help: item.isPinned ? "Unpin" : "Pin", action: onPin)
                        actionButton(icon: "trash", help: "Delete", action: onDelete, isDestructive: true)
                    }
                    .transition(.opacity)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isHovered ? Color.primary.opacity(0.06) : Color.clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.15), value: isHovered)
        .animation(.easeInOut(duration: 0.2), value: isCopied)
    }

    private func actionButton(icon: String, help: String, action: @escaping () -> Void, isDestructive: Bool = false) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 11))
                .foregroundStyle(isDestructive ? .red : .secondary)
                .frame(width: 24, height: 24)
                .background(
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.primary.opacity(0.06))
                )
        }
        .buttonStyle(.plain)
        .help(help)
    }

    private var categoryColor: Color {
        switch item.category {
        case .text: return .gray
        case .url: return .blue
        case .code: return .green
        case .email: return .orange
        case .number: return .purple
        case .path: return .brown
        }
    }

    private func timeAgoString(from date: Date) -> String {
        let interval = Date().timeIntervalSince(date)

        if interval < 60 { return "Just now" }
        if interval < 3600 { return "\(Int(interval / 60))m ago" }
        if interval < 86400 { return "\(Int(interval / 3600))h ago" }
        if interval < 604800 { return "\(Int(interval / 86400))d ago" }

        let formatter = DateFormatter()
        formatter.dateStyle = .short
        return formatter.string(from: date)
    }
}

// MARK: - Preview

#Preview {
    ClipboardContentView()
        .frame(width: 380, height: 500)
}
