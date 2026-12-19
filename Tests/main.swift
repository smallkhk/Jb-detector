import Foundation

func verify(_ path: Finding, _ images: [String?], _ expected: Finding, _ summary: String) {
    let result = Scanner.scan(device: true, path: { path }, images: { images })
    precondition(result.path == path && result.library == expected && result.summary == summary)
}
verify(.absent, ["/usr/lib/libSystem.dylib"], .absent, "No signs found")
verify(.absent, ["other-ElleKit.dylib"], .absent, "No signs found")
verify(.seen, [], .unknown, "Signs detected")
verify(.unknown, [nil, "/x/ElleKit.dylib"], .seen, "Signs detected")
verify(.absent, ["/x/MobileSubstrate.dylib"], .seen, "Signs detected")
verify(.unknown, ["main"], .absent, "Inconclusive")
verify(.absent, [nil], .unknown, "Inconclusive")
verify(.absent, [], .unknown, "Inconclusive")
let simulator = Scanner.scan(device: false, path: { fatalError() }, images: { fatalError() })
precondition(simulator.path == .skipped && simulator.library == .skipped && simulator.summary == "Inconclusive")
print("9 scan tests passed")
