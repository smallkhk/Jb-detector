import plistlib
import sys
import zipfile

def check(filename):
    root = "Payload/JBDetector.app/"
    with zipfile.ZipFile(filename) as archive:
        names = archive.namelist()
        if archive.testzip() or len(names) != len(set(names)):
            raise ValueError("Invalid ZIP")
        for name in names:
            if (name != "Payload/" and not name.startswith(root)) or ".." in name.split("/"):
                raise ValueError(name)
        info = plistlib.loads(archive.read(root + "Info.plist"))
        if (info["CFBundleExecutable"] != "JBDetector" or
                info["CFBundlePackageType"] != "APPL" or
                info["CFBundleSupportedPlatforms"] != ["iPhoneOS"]):
            raise ValueError("Unexpected bundle")
        binary = archive.getinfo(root + "JBDetector")
        if not binary.file_size or not (binary.external_attr >> 16) & 0o111:
            raise ValueError("Missing executable contents or mode")
        if any("_CodeSignature/" in n or n.endswith(".mobileprovision") for n in names):
            raise ValueError("Unexpected signing files")

if __name__ == "__main__":
    check(sys.argv[1])
    print("Unsigned Payload structure verified")
