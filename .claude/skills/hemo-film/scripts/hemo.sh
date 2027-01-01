#!/usr/bin/env bash
# Helper for the hemo-film skill: new, sheet, still.
set -euo pipefail
cd "$(dirname "$0")/../../../.."

die() { echo "hemo.sh: $*" >&2; exit 1; }

cmd=${1:-}; name=${2:-}
[[ $cmd =~ ^(new|sheet|still)$ ]] || die "usage: hemo.sh new|sheet|still <film-name> [frame]"
[[ $name =~ ^[a-z][a-z0-9]*(-[a-z0-9]+)*$ ]] || die "film name must look like kopi-senja"
pkg=${name//-/_}
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) ext=.exe ;; *) ext= ;; esac
exe=out/$name$ext
blood=$(command -v blood || echo "$HOME/.blood/bin/blood$ext")
[[ -x $blood ]] || die "blood not found; install it or add it to PATH"
mkdir -p out

case $cmd in
new)
    dir=films/$name
    [[ -e $dir ]] && die "$dir already exists"
    type=$(awk -F- '{for (i = 1; i <= NF; i++) printf "%s%s", toupper(substr($i, 1, 1)), substr($i, 2)}' <<<"$name")
    mkdir -p "$dir"
    sed -e "s/first_beat/$pkg/g" -e "1s/.*/\/\/\/ \`$pkg\`: a hemo film./" films/first-beat/package.blood > "$dir/package.blood"
    sed -e "s/first_beat/$pkg/g" -e "s/first-beat/$name/g" -e "s/FirstBeat/$type/g" films/first-beat/main.blood > "$dir/main.blood"
    cat > "$dir/film.blood" <<BLOOD
/// $type: say what the film shows.
namespace $pkg

priv const BACK: u32 = 0x12161c
priv const MAIN: u32 = 0xf4f1ea

@derive(Copy)
pub struct $type {}

impl hemo.Film for $type {
    fn reel(film: $type) -> hemo.Reel { hemo.Reel { w: 1280, h: 720, fps: 30, frames: 300 } }

    fn draw(film: $type, mut f: hemo.Frame) {
        f.canvas.clear(hemo.hex(BACK))
        f.scene("opening", 0.0, 300.0) { mut s => opening(mut s) }
    }
}

priv fn solid(rgb: u32) -> hemo.Paint { .Solid(hemo.hex(rgb)) }

priv fn opening(mut s: hemo.Frame) {
    let rise = hemo.ease(s.now, 0.0, 20.0, 40.0, 0.0, motion.Ease.glide())
    let pop = hemo.spring(s.now, s.fps, 0.0, 0.5, 0.3)
    s.group(hemo.Pose { x: 640.0, y: 360.0 + rise, scale: pop }) { mut g =>
        g.text("$name", 0.0, 30.0, hemo.Type { size: 90.0, weight: .Bold, align: .Center }, solid(MAIN))
    }
}
BLOOD
    "$blood" pkg lock
    echo "made $dir; edit $dir/film.blood"
    ;;
sheet)
    [[ -d films/$name ]] || die "films/$name does not exist"
    "$blood" check --all-errors
    "$blood" build "$pkg.main" -o "$exe"
    "./$exe" -o "out/$name.mp4" 2>&1 | { grep -v '^hemo: frame ' || true; }
    frames=$(ffprobe -v error -select_streams v:0 -count_packets -show_entries stream=nb_read_packets -of csv=p=0 "out/$name.mp4" | tr -dc 0-9)
    # Twelve frames from the first to the last, both included.
    pick=; list=
    for i in $(seq 0 11); do n=$(( i * (frames - 1) / 11 )); pick+="${pick:++}eq(n,$n)"; list+=" $n"; done
    ffmpeg -hide_banner -loglevel error -y -i "out/$name.mp4" \
        -vf "select='$pick',scale='if(gt(iw,ih),480,-2)':'if(gt(iw,ih),-2,480)',tile=4x3:padding=6:color=gray" \
        -frames:v 1 "out/$name-sheet.png"
    echo "sheet: out/$name-sheet.png, $frames frames, left to right:$list"
    ;;
still)
    [[ ${3:-} =~ ^[0-9]+$ ]] || die "which frame? hemo.sh still $name 45"
    [[ -x $exe ]] || die "run 'hemo.sh sheet $name' first"
    "./$exe" --still "$3" -o "out/$name-$3.png"
    ;;
esac
