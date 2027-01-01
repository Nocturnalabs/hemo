#!/usr/bin/env bash
# Helper for the hemo-film skill: new, voices, sheet, lines, still.
set -euo pipefail
cd "$(dirname "$0")/../../../.."

die() { echo "hemo.sh: $*" >&2; exit 1; }

cmd=${1:-}; name=${2:-}
[[ $cmd =~ ^(new|voices|sheet|lines|still)$ ]] || die "usage: hemo.sh new|voices|sheet|lines|still <film-name> [--plain | frame]"
[[ $name =~ ^[a-z][a-z0-9]*(-[a-z0-9]+)*$ ]] || die "film name must look like rainy-day"
pkg=${name//-/_}
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) ext=.exe ;; *) ext= ;; esac
exe=out/$name$ext
blood=$(command -v blood || echo "$HOME/.blood/bin/blood$ext")
[[ -x $blood ]] || die "blood not found; install it or add it to PATH"
skill=.claude/skills/hemo-film
mkdir -p out

# Python is only needed for stories.
voices() {
    local py
    for py in python3 python; do
        if "$py" -c 'import sys; sys.exit(sys.version_info < (3, 8))' 2>/dev/null; then "$py" "$skill/scripts/voices.py" "films/$name" "$@"; return; fi
    done
    die "Python 3.8 or newer was not found; install it with NumPy to make voices"
}

case $cmd in
new)
    dir=films/$name
    [[ -e $dir ]] && die "$dir already exists"
    [[ ${3:-} == '' || ${3:-} == --plain ]] || die "new takes only --plain after the name"
    type=$(awk -F- '{for (i = 1; i <= NF; i++) printf "%s%s", toupper(substr($i, 1, 1)), substr($i, 2)}' <<<"$name")
    mkdir -p "$dir"
    sed -e "s/dress_up/$pkg/g" -e "1s/.*/\/\/\/ \`$pkg\`: a hemo film./" films/dress-up/package.blood > "$dir/package.blood"
    sed -e "s/dress_up/$pkg/g" -e "s/dress-up/$name/g" -e "s/DressUp/$type/g" films/dress-up/main.blood > "$dir/main.blood"
    if [[ ${3:-} != --plain ]]; then
        mkdir "$dir/assets"
        cp "$skill/templates/story/assets/script.txt" "$dir/assets/"
        sed -e "s/@PKG@/$pkg/g" -e "s/@NAME@/$name/g" -e "s/@TYPE@/$type/g" "$skill/templates/story/film.blood" > "$dir/film.blood"
        "$blood" pkg lock
        voices
        echo "made $dir, a small story; edit $dir/assets/script.txt, then $dir/film.blood"
        exit
    fi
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
voices)
    voices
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
lines)
    [[ -f out/$name.mp4 ]] || die "run 'hemo.sh sheet $name' first"
    rate=$(ffprobe -v error -select_streams v:0 -show_entries stream=r_frame_rate -of csv=p=0 "out/$name.mp4" | tr -dc 0-9/)
    times=$(voices --times)
    # The frame in the middle of each line.
    picks=$(awk -v rate="$rate" '{split(rate, r, "/"); printf "%s%d", (NR > 1 ? " " : ""), ($1 + $2) / 2 * r[1] / r[2]}' <<<"$times")
    count=$(wc -w <<<"$picks"); cols=$(( count < 5 ? count : 5 )); pick=
    for n in $picks; do pick+="${pick:++}eq(n,$n)"; done
    ffmpeg -hide_banner -loglevel error -y -i "out/$name.mp4" \
        -vf "select='$pick',scale='if(gt(iw,ih),480,-2)':'if(gt(iw,ih),-2,640)',tile=${cols}x$(( (count + cols - 1) / cols )):padding=6:color=gray" \
        -frames:v 1 "out/$name-lines.png"
    echo "$times"
    echo "lines: out/$name-lines.png, left to right, frames $picks"
    ;;
still)
    [[ ${3:-} =~ ^[0-9]+$ ]] || die "which frame? hemo.sh still $name 45"
    [[ -x $exe ]] || die "run 'hemo.sh sheet $name' first"
    "./$exe" --still "$3" -o "out/$name-$3.png"
    ;;
esac
