# JB Detector

Open JBDetector.xcodeproj in Xcode 16 or later. Choose an iPhone running iOS 16 or later and select your own signing team and unique bundle ID for device testing. Run and tap Scan. On a simulator expect Inconclusive and two skipped checks. On hardware check both rows, then tap Scan again to refresh. There is no background scan, network service, analytics or persistent scan history.

The read-only lstat check looks for /var/jb, including a symlink. This path is associated with rootless environments such as Dopamine. The second check compares exact library filenames in this process against a small set of tweak loaders. One match triggers Signs detected. Two negative observations yield No signs found. Otherwise the result is Inconclusive. Sandbox filtering, renamed libraries, disabled injection and unrelated files can mislead either check. No result verifies integrity or identifies a jailbreak family.

## Tests and unsigned build

Run from the project root with Swift installed.

    swiftc Core/Scanner.swift Tests/main.swift -o scan-tests
    ./scan-tests

On a Mac with Xcode selected, run `bash build.sh` to test, compile for iPhone, check arm64 and validate the unsigned archive. The app uses only system frameworks.

For GitHub Actions, use Actions → Build unsigned iPhone IPA → Run workflow. No push triggers a build. Download the JBDetector-unsigned artifact within one day and extract its ZIP. Check the IPA with `python3 verify.py JBDetector-unsigned.ipa`.

The unsigned IPA cannot be installed normally. Sign and provision with your own Apple development credentials in Xcode for installation. Never commit credentials.
