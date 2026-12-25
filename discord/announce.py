"""Posts the newest MeowCast release to Discord.

The channel address comes only from the DISCORD_WEBHOOK secret and is never printed.
Whatever goes wrong here, the release itself stays published, so this always ends normally.
"""
import json
import os
import re
import urllib.error
import urllib.request

REPO = os.environ.get("GITHUB_REPOSITORY", "Imaginairium/MeowCast")
AGENT = "MeowCast-Announcer (https://github.com/Imaginairium/MeowCast, 1.0)"
ADDRESS = re.compile(r"https://(?:(?:canary|ptb)\.)?discord(?:app)?\.com/api/(?:v\d+/)?webhooks/\d+/[\w-]+")
ICON = "https://raw.githubusercontent.com/%s/main/discord/cat.png" % REPO


def warn(text):
    print("::warning::Discord: " + text)


def plain(text):
    """Keeps release notes from turning into Discord formatting or pings."""
    return re.sub(r"([\\*_~`|>\[\]#@])", r"\\\1", text)


def latest():
    headers = {"User-Agent": AGENT, "Accept": "application/vnd.github+json"}
    if os.environ.get("GH_TOKEN"):
        headers["Authorization"] = "Bearer " + os.environ["GH_TOKEN"]
    request = urllib.request.Request("https://api.github.com/repos/%s/releases/latest" % REPO, headers=headers)
    with urllib.request.urlopen(request, timeout=20) as reply:
        return json.load(reply)


def message(release):
    version = release["tag_name"].lstrip("v")
    notes = [line.lstrip("-* ").strip() for line in (release.get("body") or "").splitlines() if line.strip()]
    files = {a["name"]: a["browser_download_url"] for a in release["assets"]}
    setup = next((url for name, url in files.items() if name.endswith(".msi")), release["html_url"])
    portable = next((url for name, url in files.items() if name.endswith(".zip")), None)
    links = "[**Installer**](%s)" % setup + ("  \u2022  [Portable](%s)" % portable if portable else "")
    return {
        "username": "MeowCast",
        "avatar_url": ICON,
        "allowed_mentions": {"parse": []},
        "embeds": [{
            "author": {"name": "New update"},
            "title": "MeowCast " + version,
            "url": release["html_url"],
            "color": 0xEE8B33,
            "description": "\n".join("\U0001F43E " + plain(n) for n in notes)[:3500] or "Small fixes.",
            "thumbnail": {"url": ICON},
            "fields": [
                {"name": "Already have it?", "value": "Open **Options > Updates** in MeowCast.", "inline": True},
                {"name": "New here?", "value": links, "inline": True},
            ],
            "footer": {"text": "Made by R for C with love"},
            "timestamp": release["published_at"],
        }],
    }


def main():
    address = os.environ.get("DISCORD_WEBHOOK", "").strip()
    if not address:
        warn("not connected yet. Save the webhook address as the DISCORD_WEBHOOK secret.")
        return
    if not ADDRESS.fullmatch(address):
        warn("DISCORD_WEBHOOK is not a Discord webhook address.")
        return
    try:
        body = json.dumps(message(latest())).encode()
    except Exception as error:
        warn("could not read the release (%s)." % type(error).__name__)
        return
    send(address, body)


def send(address, body):
    request = urllib.request.Request(address, body, {"Content-Type": "application/json", "User-Agent": AGENT})
    try:
        with urllib.request.urlopen(request, timeout=20) as reply:
            print("Discord: posted (%d)." % reply.status)
    except urllib.error.HTTPError as error:
        warn("refused the post (%d). %s" % (error.code, "The webhook was probably deleted." if error.code in (401, 404) else "It can be sent again from the Actions tab."))
    except Exception as error:
        warn("could not be reached (%s)." % type(error).__name__)


if __name__ == "__main__":
    main()
