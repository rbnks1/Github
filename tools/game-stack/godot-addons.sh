#!/bin/bash
# Drops the latest release of Terrain3D, Voxel Tools and Effekseer into a Godot 4 project's addons/ folder.
# Usage: bash tools/game-stack/godot-addons.sh /path/to/godot-project [terrain3d] [voxel] [effekseer]
# (no names = all three). Needs internet, python3. Then enable them in Project > Project Settings > Plugins.
# Jolt Physics and Recast are already inside Godot 4.4+: Project Settings > Physics > 3D > Physics Engine = Jolt Physics;
# Recast runs Godot's NavigationRegion3D / NavigationAgent3D.
set -eu
PROJ="${1:?give a Godot project folder (the one with project.godot)}"; shift || true
[ -f "$PROJ/project.godot" ] || { echo "no project.godot in $PROJ"; exit 1; }
WANT="${*:-terrain3d voxel effekseer}"
python3 -I - "$PROJ" $WANT <<'EOF'
import io, json, os, sys, urllib.request, zipfile
proj, want = sys.argv[1], sys.argv[2:]
repos = {  # name: (repo, words the asset name should contain)
    "terrain3d": ("TokisanGames/Terrain3D", []),
    "voxel":     ("Zylann/godot_voxel", ["extension"]),
    "effekseer": ("effekseer/EffekseerForGodot4", []),
}
def get(url):
    req = urllib.request.Request(url, headers={"Accept": "application/vnd.github+json", "User-Agent": "game-stack"})
    return urllib.request.urlopen(req, timeout=120).read()
for name in want:
    repo, words = repos[name]
    rel = json.loads(get(f"https://api.github.com/repos/{repo}/releases/latest"))
    zips = [a for a in rel["assets"] if a["name"].endswith(".zip")]
    pick = [a for a in zips if all(w in a["name"].lower() for w in words)] or zips
    if not pick:
        print(f"{name}: no zip in {repo} {rel['tag_name']}, get it from the Godot Asset Library"); continue
    asset = pick[0]
    z = zipfile.ZipFile(io.BytesIO(get(asset["browser_download_url"])))
    n = 0
    for m in z.namelist():
        i = m.find("addons/")
        if i < 0 or m.endswith("/"): continue
        dest = os.path.join(proj, m[i:])
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        with open(dest, "wb") as f: f.write(z.read(m))
        n += 1
    print(f"{name}: {asset['name']} ({rel['tag_name']}) -> {n} files in {proj}/addons")
EOF
