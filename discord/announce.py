"""Posts the newest MeowCast release to Discord, with pictures/<version>.png in it if there is one.

"announce.py posts" sends the posts named in posts/now.txt instead, one name on each line:
posts/<name>.txt has a title line and the text, posts/<name>.png is the picture.

The channel address comes only from the DISCORD_WEBHOOK secret and is never printed.
Versions named in quiet.txt are published without a post, for small fixes that share the next one.
Whatever goes wrong here, the release itself stays published, so this always ends normally.
"""
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request

REPO = os.environ.get("GITHUB_REPOSITORY", "Imaginairium/MeowCast")
AGENT = "MeowCast-Announcer (https://github.com/Imaginairium/MeowCast, 1.0)"
ADDRESS = re.compile(r"https://(?:(?:canary|ptb)\.)?discord(?:app)?\.com/api/(?:v\d+/)?webhooks/\d+/[\w-]+")
HERE = os.path.dirname(os.path.abspath(__file__))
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
    setup = next((url for kind in (".exe", ".msi") for name, url in files.items() if name.startswith("MeowCast_Setup") and name.endswith(kind)), release["html_url"])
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


def picture(*path):
    """The picture and its name, or None. A post never fails because of its picture."""
    file = os.path.join(HERE, *path)
    try:
        with open(file, "rb") as f:
            data = f.read()
    except OSError:
        return None
    if not data.startswith(b"\x89PNG") or len(data) > 8 * 1024 * 1024:
        warn("%s was left out, it isn't a PNG of at most 8 MB." % path[-1])
        return None
    return "meowcast-" + re.sub(r"[^\w-]", "-", path[-1][:-4]) + ".png", data


def quiet(version):
    try:
        with open(os.path.join(HERE, "quiet.txt"), encoding="utf-8") as f:
            return version in f.read().split()
    except OSError:
        return False


def pack(post, image):
    """The request body and its type. A picture goes along as a file that the embed points to."""
    if not image:
        return json.dumps(post).encode(), "application/json"
    name, data = image
    post["embeds"][0]["image"] = {"url": "attachment://" + name}
    edge = "meowcast" + os.urandom(12).hex()
    head = '--%s\r\nContent-Disposition: form-data; name="%s"%s\r\nContent-Type: %s\r\n\r\n'
    body = (head % (edge, "payload_json", "", "application/json")).encode() + json.dumps(post).encode()
    body += b"\r\n" + (head % (edge, "files[0]", '; filename="%s"' % name, "image/png")).encode() + data
    return body + ("\r\n--%s--\r\n" % edge).encode(), "multipart/form-data; boundary=" + edge


def extra(name):
    with open(os.path.join(HERE, "posts", name + ".txt"), encoding="utf-8") as f:
        title, _, text = f.read().strip().partition("\n")
    return {
        "username": "MeowCast",
        "avatar_url": ICON,
        "allowed_mentions": {"parse": []},
        "embeds": [{
            "title": title.strip("* "),
            "url": "https://github.com/%s/releases/latest" % REPO,
            "color": 0xEE8B33,
            "description": text.strip()[:3500],
            "footer": {"text": "Made by R for C with love"},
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
    if sys.argv[1:] == ["posts"]:
        with open(os.path.join(HERE, "posts", "now.txt"), encoding="utf-8") as f:
            names = [n for n in f.read().split() if re.fullmatch(r"[\w.-]+", n)]
        for name in names[:5]:
            try:
                body = pack(extra(name), picture("posts", name + ".png"))
            except Exception as error:
                warn("could not read the post %s (%s)." % (name, type(error).__name__))
                continue
            print(name)
            send(address, *body)
            time.sleep(2)      # keeps them in order
        return
    try:
        release = latest()
        if quiet(release["tag_name"].lstrip("v")):
            print("Discord: %s is in quiet.txt, so there's no post." % release["tag_name"])
            return
        body = pack(message(release), picture("pictures", release["tag_name"].lstrip("v") + ".png"))
    except Exception as error:
        warn("could not read the release (%s)." % type(error).__name__)
        return
    send(address, *body)


def send(address, body, kind):
    # wait=true makes Discord answer with the post's number, which is needed to replace or remove it later
    request = urllib.request.Request(address + "?wait=true", body, {"Content-Type": kind, "User-Agent": AGENT})
    try:
        with urllib.request.urlopen(request, timeout=20) as reply:
            number = re.search(rb'"id"\s*:\s*"(\d+)"', reply.read(4000))
            print("Discord: posted (%d), number %s." % (reply.status, number.group(1).decode() if number else "unknown"))
    except urllib.error.HTTPError as error:
        warn("refused the post (%d). %s" % (error.code, "The webhook was probably deleted." if error.code in (401, 404) else "It can be sent again from the Actions tab."))
    except Exception as error:
        warn("could not be reached (%s)." % type(error).__name__)


if __name__ == "__main__":
    main()
