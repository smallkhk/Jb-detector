import Foundation

func verify(_ path: Finding, _ images: [String?], _ expected: Finding, _ summary: String) {
    let result = Scanner.scan(device: true, path: { _ in path }, images: { images })
    precondition(result.checks[0].finding == path && result.checks[4].finding == expected && result.summary == summary)
}
verify(.absent, ["/usr/lib/libSystem.dylib"], .absent, "No signs found")
verify(.absent, ["other-ElleKit.dylib"], .absent, "No signs found")
verify(.seen, [], .unknown, "Signs detected")
verify(.unknown, [nil, "/x/ElleKit.dylib"], .seen, "Signs detected")
verify(.absent, ["/x/MobileSubstrate.dylib"], .seen, "Signs detected")
verify(.unknown, ["main"], .absent, "Inconclusive")
verify(.absent, [nil], .unknown, "Inconclusive")
verify(.absent, [], .unknown, "Inconclusive")
let simulator = Scanner.scan(device: false, path: { _ in fatalError() }, images: { fatalError() })
precondition(simulator.checks.allSatisfy { $0.finding == .skipped } && simulator.summary == "Inconclusive")
print("9 scan tests passed")
for (_, locations) in Scanner.groups {
    for target in locations {
        let report = Scanner.scan(device: true, path: { $0 == target ? .seen : .unknown }, images: { [] })
        precondition(report.summary == "Signs detected" && report.checks.contains { $0.detail == target })
    }
}
for name in Scanner.names {
    verify(.absent, ["/x/" + name.uppercased()], .seen, "Signs detected")
}
verify(.absent, ["/var/jb/usr/lib/example.dylib"], .absent, "Signs detected")
verify(.absent, ["/var/jb2/example.dylib"], .absent, "No signs found")
verify(.absent, ["/bundle/var/jb/example.dylib"], .absent, "No signs found")
verify(.absent, [""], .unknown, "Inconclusive")
print("29 additional fixture tests passed")
