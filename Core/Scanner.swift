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

struct Check {
    let title: String
    let detail: String
    let finding: Finding
}

struct Report {
    let checks: [Check]

    var summary: String {
        if checks.contains(where: { $0.finding == .seen }) { return "Signs detected" }
        if !checks.isEmpty && checks.allSatisfy({ $0.finding == .absent }) { return "No signs found" }
        return "Inconclusive"
    }
}

enum Scanner {
    static let groups = [
        ("Rootless paths", ["/var/jb", "/private/var/jb"]),
        ("Tweak folders", ["/Library/MobileSubstrate/DynamicLibraries", "/usr/lib/TweakInject",
                           "/var/jb/Library/MobileSubstrate/DynamicLibraries", "/var/jb/usr/lib/TweakInject"]),
        ("Hook libraries", ["/Library/Frameworks/CydiaSubstrate.framework/CydiaSubstrate",
                            "/usr/lib/libhooker.dylib", "/usr/lib/libsubstitute.dylib",
                            "/var/jb/usr/lib/libellekit.dylib", "/var/jb/usr/lib/libhooker.dylib"]),
        ("Package databases", ["/var/lib/dpkg/status", "/var/jb/var/lib/dpkg/status",
                               "/var/lib/apt/lists", "/var/jb/var/lib/apt/lists"])
    ]
    static let names: Set<String> = [
        "ellekit.dylib", "libellekit.dylib", "mobilesubstrate.dylib", "cydiasubstrate",
        "substitute-inserter.dylib", "libhooker.dylib", "libsubstitute.dylib",
        "substituteloader.dylib", "tweakinject.dylib", "libsubstrate.dylib"
    ]

    static func scan(device: Bool, path: (String) -> Finding, images: () -> [String?]) -> Report {
        var checks = groups.map { title, paths -> Check in
            let results = device ? paths.map(path) : []
            if let i = results.firstIndex(of: .seen) {
                return Check(title: title, detail: paths[i], finding: .seen)
            }
            let status: Finding = !device ? .skipped : (results.contains(.unknown) ? .unknown : .absent)
            return Check(title: title, detail: "\(paths.count) locations", finding: status)
        }
        let list = device ? images() : []
        let loaded = list.compactMap { $0 }
        let incomplete = list.isEmpty || list.contains(nil) || loaded.contains("")
        let fallback: Finding = !device ? .skipped : (incomplete ? .unknown : .absent)
        let match = loaded.map { ($0 as NSString).lastPathComponent }.first {
            names.contains($0.lowercased())
        }
        checks.append(Check(title: "Loaded libraries", detail: match ?? "Known hook names",
                            finding: match == nil ? fallback : .seen))
        let folders = ["/var/jb/", "/private/var/jb/", "/Library/MobileSubstrate/DynamicLibraries/",
                       "/usr/lib/TweakInject/"]
        let folder = folders.first { prefix in loaded.contains { $0.hasPrefix(prefix) } }
        checks.append(Check(title: "Library origins", detail: folder ?? "This process only",
                            finding: folder == nil ? fallback : .seen))
        return Report(checks: checks)
    }

    #if os(iOS)
    #if targetEnvironment(simulator) || targetEnvironment(macCatalyst)
    static let device = false
    #else
    static var device: Bool { !ProcessInfo.processInfo.isiOSAppOnMac }
    #endif

    static func run() -> Report {
        scan(device: device, path: { location in
            var metadata = stat()
            if lstat(location, &metadata) == 0 { return .seen }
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
