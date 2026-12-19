import Foundation
#if os(iOS)
import MachO
import Darwin
#endif

enum Finding: String {
    case seen = "Detected"
    case absent = "Not visible"
    case unknown = "Unavailable"
    case skipped = "Skipped"
}

struct Report {
    let path: Finding
    let library: Finding

    var summary: String {
        if path == .seen || library == .seen { return "Signs detected" }
        if path == .absent && library == .absent { return "No signs found" }
        return "Inconclusive"
    }
}

enum Scanner {
    static let names: Set<String> = [
        "ellekit.dylib", "libellekit.dylib", "mobilesubstrate.dylib",
        "substitute-inserter.dylib", "libhooker.dylib"
    ]

    static func scan(device: Bool, path: () -> Finding, images: () -> [String?]) -> Report {
        guard device else { return Report(path: .skipped, library: .skipped) }
        let list = images()
        let matched = list.compactMap { $0 }.contains {
            names.contains(($0 as NSString).lastPathComponent.lowercased())
        }
        let incomplete = list.isEmpty || list.contains(nil)
        return Report(path: path(), library: matched ? .seen : (incomplete ? .unknown : .absent))
    }

    #if os(iOS)
    #if targetEnvironment(simulator) || targetEnvironment(macCatalyst)
    static let device = false
    #else
    static var device: Bool { !ProcessInfo.processInfo.isiOSAppOnMac }
    #endif

    static func run() -> Report {
        scan(device: device, path: {
            var metadata = stat()
            if lstat("/var/jb", &metadata) == 0 { return .seen }
            return errno == ENOENT ? .absent : .unknown
        }, images: {
            (0..<_dyld_image_count()).map { index -> String? in
                guard let name = _dyld_get_image_name(index) else { return nil }
                return String(validatingUTF8: name)
            }
        })
    }
    #endif
}
