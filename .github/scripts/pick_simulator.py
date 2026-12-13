"""Pick the iOS simulator for the UI tests and print it as GitHub env lines.

Prefers an iPhone 16 on iOS 18 (the device the course recommends). If the runner has
no iPhone 16, it creates one on the newest iOS runtime that supports it; failing that,
it takes the newest iPhone available.
"""
import json
import re
import subprocess


def simctl_json(*args):
    out = subprocess.check_output(["xcrun", "simctl", "list", *args, "-j"])
    return json.loads(out)


def ios_version(runtime_id):
    m = re.search(r"iOS-(\d+)-(\d+)", runtime_id)
    return (int(m.group(1)), int(m.group(2))) if m else None


def main():
    devices = simctl_json("devices", "available")["devices"]
    phones = []
    for runtime_id, devs in devices.items():
        ver = ios_version(runtime_id)
        if ver is None:
            continue
        for d in devs:
            if d["name"].startswith("iPhone"):
                phones.append((d["name"], ver, d["udid"]))

    iphone16 = [p for p in phones if p[0] == "iPhone 16"]
    if not iphone16:
        runtimes = simctl_json("runtimes", "available")["runtimes"]
        for rt in sorted(runtimes, key=lambda r: ios_version(r["identifier"]) or (0, 0), reverse=True):
            ver = ios_version(rt["identifier"])
            types = [t["identifier"] for t in rt.get("supportedDeviceTypes", [])]
            if ver and "com.apple.CoreSimulator.SimDeviceType.iPhone-16" in types:
                udid = subprocess.check_output(
                    ["xcrun", "simctl", "create", "iPhone 16",
                     "com.apple.CoreSimulator.SimDeviceType.iPhone-16", rt["identifier"]]
                ).decode().strip()
                iphone16 = [("iPhone 16", ver, udid)]
                break

    pool = iphone16 or phones
    # iOS 18 first, then the newest version
    name, ver, udid = max(pool, key=lambda p: (p[1][0] == 18, p[1]))
    print(f"SIM_UDID={udid}")
    print(f"SIM_NAME={name}")
    print(f"SIM_OS=iOS {ver[0]}.{ver[1]}")


if __name__ == "__main__":
    main()
