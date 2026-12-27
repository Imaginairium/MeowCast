# Writes versions.txt, the list behind the version menu in MeowCast. Run by the workflows after a version is published.
# Usage: versions.py <file to write>. Needs gh and the full history of publish-beta/.
import json, re, subprocess, sys

REPO = "Imaginairium/MeowCast"
FIRST_NORMAL, FIRST_BETA = (12, 24, 0), (12, 24, 907)   # older ones lack the beta switch, or have a broken F6


def run(*command):
    return subprocess.run(command, capture_output=True, check=True).stdout.decode("utf-8", "replace")


def number(text):
    parts = [int(n) for n in text.split(".")]
    return tuple(parts + [0] * (3 - len(parts)))


def beta_notes():
    """What each beta said was new, from the commit that published it."""
    found = {}
    for commit in run("git", "log", "--format=%H", "--", "publish-beta").split():
        names = run("git", "ls-tree", "--name-only", commit, "publish-beta/").split("\n")
        exe = [re.search(r"MeowCast_v([\d_]+)\.exe$", n) for n in names]
        exe = [m.group(1).replace("_", ".") for m in exe if m]
        if len(exe) == 1 and exe[0] not in found and "publish-beta/notes.txt" in names:
            found[exe[0]] = [n.strip().lstrip("\ufeff") for n in run("git", "show", commit + ":publish-beta/notes.txt").split("\n") if n.strip()]
    return found


def main():
    entries, notes = {}, beta_notes()
    for release in json.loads(run("gh", "api", "repos/%s/releases?per_page=100" % REPO)):
        if release["draft"]:
            continue
        if release["tag_name"] == "beta":
            for asset in release["assets"]:
                m = re.match(r"MeowCast_v([\d_]+)\.exe$", asset["name"])
                digest = asset.get("digest") or ""
                if not m or not digest.startswith("sha256:"):
                    continue
                version = m.group(1).replace("_", ".")
                if number(version) < FIRST_BETA:
                    continue
                entries[number(version)] = ["version=" + version, "exe=" + asset["name"], "exe-size=%d" % asset["size"], "exe-sha256=" + digest[7:]] + ["note=" + n for n in notes.get(version, [])]
        elif re.match(r"v[\d.]+$", release["tag_name"]) and not release["prerelease"] and number(release["tag_name"][1:]) >= FIRST_NORMAL:
            text = run("gh", "release", "download", release["tag_name"], "--repo", REPO, "--pattern", "update.txt", "--output", "-")
            entries[number(release["tag_name"][1:])] = [line.strip().lstrip("\ufeff") for line in text.split("\n") if line.strip()]
    if not any(n[2] < 900 for n in entries):
        sys.exit("no versions found, so the list stays as it was")
    with open(sys.argv[1], "w", encoding="utf-8", newline="\n") as out:
        out.write("\n".join("\n".join(entries[n]) + "\n" for n in sorted(entries, reverse=True)))
    print("\n".join("%d.%d.%d" % n for n in sorted(entries, reverse=True)))


main()
