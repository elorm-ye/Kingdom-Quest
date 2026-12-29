"""Verify the actual APK through both demo roles and update entry points."""
import re
import subprocess
import time
import xml.etree.ElementTree as ET

PACKAGE = "com.kingdomquest.kingdom_quest"

def adb(*args):
    return subprocess.check_output(["adb", *args], text=True, stderr=subprocess.STDOUT)

def screen():
    adb("shell", "uiautomator", "dump", "/sdcard/kingdom-quest-smoke.xml")
    return ET.fromstring(adb("shell", "cat", "/sdcard/kingdom-quest-smoke.xml"))

def find(label, *, tap=False, seconds=45):
    labels = (label,) if isinstance(label, str) else label
    end = time.monotonic() + seconds
    while time.monotonic() < end:
        try:
            for node in screen().iter("node"):
                text = node.get("text", "") + " " + node.get("content-desc", "")
                if any(option.lower() in text.lower() for option in labels):
                    if tap:
                        x1, y1, x2, y2 = map(int, re.findall(r"\d+", node.get("bounds", "")))
                        adb("shell", "input", "tap", str((x1+x2)//2), str((y1+y2)//2))
                    print("Verified:", label, flush=True)
                    return
        except (subprocess.CalledProcessError, ET.ParseError, ValueError):
            pass
        time.sleep(1)
    raise RuntimeError("Screen did not show: " + str(label))

def launch():
    print(adb("shell", "am", "start", "-W", "-n", PACKAGE + "/.MainActivity"))
    find("Welcome back")

def scroll_to(label, tries=10):
    sizes = re.findall(r"(\d+)x(\d+)", adb("shell", "wm", "size"))
    width, height = map(int, sizes[-1])
    for _ in range(tries):
        try:
            find(label, tap=True, seconds=4)
            return
        except RuntimeError:
            adb("shell", "input", "swipe", str(width//2), str(int(height*.80)),
                str(width//2), str(int(height*.30)), "500")
    raise RuntimeError("Could not scroll to " + label)

def verify_update():
    find("App updates")
    find("Installed: v")
    find(["No verified in-app update", "latest verified version", "is available", "Could not check for updates"], seconds=90)
    assert adb("shell", "pidof", PACKAGE).strip()

print(adb("install", "dist/kingdom-quest.apk"))
launch()
scroll_to("Demo Member")
find("Profile", tap=True)
find("Settings", tap=True)
scroll_to("App updates")
verify_update()
# Clear only this disposable emulator installation to exercise the other role.
adb("shell", "pm", "clear", PACKAGE)
launch()
scroll_to("Demo Admin")
find("More", tap=True)
scroll_to("App updates")
verify_update()
print("KINGDOM_QUEST_ANDROID_SMOKE_OK")
