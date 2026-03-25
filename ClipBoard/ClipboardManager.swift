import Foundation
import AppKit
import Combine

/// Represents a single clipboard history entry
struct ClipboardItem: Identifiable, Codable, Equatable {
    let id: UUID
    let content: String
    let timestamp: Date
    let sourceApp: String?
    var isPinned: Bool
    var category: ClipCategory

    init(content: String, sourceApp: String? = nil, isPinned: Bool = false) {
        self.id = UUID()
        self.content = content
        self.timestamp = Date()
        self.sourceApp = sourceApp
        self.isPinned = isPinned
        self.category = ClipCategory.detect(from: content)
    }

    static func == (lhs: ClipboardItem, rhs: ClipboardItem) -> Bool {
        lhs.id == rhs.id
    }
}

/// Auto-detected content categories
enum ClipCategory: String, Codable, CaseIterable {
    case text = "Text"
    case url = "URL"
    case code = "Code"
    case email = "Email"
    case number = "Number"
    case path = "Path"

    var icon: String {
        switch self {
        case .text: return "doc.text"
        case .url: return "link"
        case .code: return "chevron.left.forwardslash.chevron.right"
        case .email: return "envelope"
        case .number: return "number"
        case .path: return "folder"
        }
    }

    var color: String {
        switch self {
        case .text: return "gray"
        case .url: return "blue"
        case .code: return "green"
        case .email: return "orange"
        case .number: return "purple"
        case .path: return "brown"
        }
    }

    static func detect(from content: String) -> ClipCategory {
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)

        // URL detection
        if trimmed.hasPrefix("http://") || trimmed.hasPrefix("https://") || trimmed.hasPrefix("www.") {
            return .url
        }

        // Email detection
        let emailRegex = try? NSRegularExpression(pattern: "^[A-Z0-9._%+-]+@[A-Z0-9.-]+\\.[A-Z]{2,}$", options: .caseInsensitive)
        if let regex = emailRegex, regex.firstMatch(in: trimmed, range: NSRange(trimmed.startIndex..., in: trimmed)) != nil {
            return .email
        }

        // Path detection
        if trimmed.hasPrefix("/") || trimmed.hasPrefix("~/") || trimmed.hasPrefix("./") || trimmed.contains("\\") && trimmed.contains(":") {
            return .path
        }

        // Code detection (heuristic)
        let codeIndicators = ["func ", "class ", "struct ", "import ", "var ", "let ", "def ", "function ", "const ", "return ", "if (", "for (", "while (", "=>", "->", "{}",  "();", "= {"]
        if codeIndicators.contains(where: { trimmed.contains($0) }) || (trimmed.contains("{") && trimmed.contains("}")) {
            return .code
        }

        // Number detection
        if Double(trimmed) != nil {
            return .number
        }

        return .text
    }
}

/// Main clipboard manager - monitors and stores clipboard history
class ClipboardManager: ObservableObject {
    static let shared = ClipboardManager()

    @Published var items: [ClipboardItem] = []
    @Published var searchText: String = ""
    @Published var selectedCategory: ClipCategory?

    private var timer: Timer?
    private var lastChangeCount: Int = 0
    private let maxItems = 200
    private let storageKey = "clipboard_history"

    var filteredItems: [ClipboardItem] {
        var result = items

        // Apply category filter
        if let category = selectedCategory {
            result = result.filter { $0.category == category }
        }

        // Apply search filter
        if !searchText.isEmpty {
            result = result.filter { $0.content.localizedCaseInsensitiveContains(searchText) }
        }

        // Pinned items first, then by timestamp
        return result.sorted { lhs, rhs in
            if lhs.isPinned != rhs.isPinned {
                return lhs.isPinned
            }
            return lhs.timestamp > rhs.timestamp
        }
    }

    private init() {
        loadFromDisk()
    }

    func startMonitoring() {
        lastChangeCount = NSPasteboard.general.changeCount
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.checkClipboard()
        }
    }

    private func checkClipboard() {
        let pasteboard = NSPasteboard.general
        guard pasteboard.changeCount != lastChangeCount else { return }
        lastChangeCount = pasteboard.changeCount

        guard let content = pasteboard.string(forType: .string), !content.isEmpty else { return }

        // Skip if same as most recent non-pinned item
        if let latest = items.first(where: { !$0.isPinned }), latest.content == content {
            return
        }

        let sourceApp = NSWorkspace.shared.frontmostApplication?.localizedName

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }

            // Remove duplicate if exists (move to top)
            self.items.removeAll { $0.content == content && !$0.isPinned }

            let item = ClipboardItem(content: content, sourceApp: sourceApp)
            self.items.insert(item, at: 0)

            // Trim to max
            let unpinned = self.items.filter { !$0.isPinned }
            if unpinned.count > self.maxItems {
                let toRemove = unpinned.suffix(unpinned.count - self.maxItems)
                self.items.removeAll { item in toRemove.contains(where: { $0.id == item.id }) }
            }

            self.saveToDisk()
        }
    }

    func paste(item: ClipboardItem) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(item.content, forType: .string)
        lastChangeCount = pasteboard.changeCount

        // Simulate Cmd+V after a tiny delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            let source = CGEventSource(stateID: .combinedSessionState)
            let keyDown = CGEvent(keyboardEventSource: source, virtualKey: 9, keyDown: true) // V key
            keyDown?.flags = .maskCommand
            let keyUp = CGEvent(keyboardEventSource: source, virtualKey: 9, keyDown: false)
            keyUp?.flags = .maskCommand
            keyDown?.post(tap: .cghidEventTap)
            keyUp?.post(tap: .cghidEventTap)
        }
    }

    func copyToClipboard(item: ClipboardItem) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(item.content, forType: .string)
        lastChangeCount = pasteboard.changeCount
    }

    func togglePin(item: ClipboardItem) {
        if let index = items.firstIndex(where: { $0.id == item.id }) {
            items[index].isPinned.toggle()
            saveToDisk()
        }
    }

    func delete(item: ClipboardItem) {
        items.removeAll { $0.id == item.id }
        saveToDisk()
    }

    func clearAll() {
        items.removeAll { !$0.isPinned }
        saveToDisk()
    }

    func clearAllIncludingPinned() {
        items.removeAll()
        saveToDisk()
    }

    // MARK: - Persistence

    private func saveToDisk() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    private func loadFromDisk() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([ClipboardItem].self, from: data) {
            items = decoded
        }
    }
}
