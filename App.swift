import SwiftUI

@main
struct DetectorApp: App {
    var body: some Scene { WindowGroup { ScanView() } }
}

struct ScanView: View {
    @State private var report: Report?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 14) {
                        Image(systemName: "magnifyingglass.circle.fill")
                            .font(.system(size: 56)).foregroundStyle(.indigo)
                            .accessibilityHidden(true)
                        Text(report?.summary ?? "Ready to scan").font(.title2.bold())
                        Text(Scanner.device ? "iPhone • Offline" : "Simulator or Mac • Checks skipped")
                            .font(.subheadline).foregroundStyle(.secondary)
                        Button("Scan") { report = Scanner.run() }
                            .buttonStyle(.borderedProminent).controlSize(.large)
                    }.frame(maxWidth: .infinity).padding(.vertical)
                }
                Section("Local checks") {
                    if let report = report {
                        ForEach(report.checks, id: \.title) { item in
                            check(item.title, item.detail, item.finding)
                        }
                    } else {
                        Text("Scan 15 file locations and the libraries loaded in this app.")
                    }
                }
                Section("Reading the result") {
                    Text("A visible path or matching library name can be a false positive. No result proves device integrity or identifies a jailbreak family such as Dopamine.")
                    Text("iOS can hide files or restrict access. Leftover files can remain after removal. No signs found can miss a jailbreak. Inconclusive means a check was unavailable or skipped and no sign was detected.")
                    Text("Results stay in memory. Nothing is saved or sent.")
                }.font(.callout)
            }.navigationTitle("JB Detector")
        }.tint(.indigo)
    }

    func check(_ title: String, _ detail: String, _ result: Finding?) -> some View {
        LabeledContent {
            Text(result?.rawValue ?? "Pending")
        } label: {
            VStack(alignment: .leading) {
                Text(title)
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}
