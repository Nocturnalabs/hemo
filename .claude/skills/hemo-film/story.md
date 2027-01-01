# Stickman stories

For cartoons with characters: a sketch, an episode, a talking scene. Read this before you write, and
[api.md](api.md) before you code.

## 1. Find the joke

Write one sentence: **someone wants something, but ...** If it is not funny or surprising there, pictures
will not save it. Then give it three beats:

1. **Setup**, 2 to 4 seconds. Who, where, and what they want. Start in the middle of it; no greetings, no title.
2. **Turn.** Something goes against what we expect. It happens where we can see it, not only in words.
3. **Punchline.** The last line or look, then 1 to 2 seconds of silence on a face. No explanation after it.

Keep it to 2 or 3 characters, one place and 10 to 30 seconds. If the user only gave a theme, write the story
yourself, and show them the script in your answer. Invent your own characters, jokes and places: a channel
that the user names is an example of pace and mood, not something to copy. Leave out real people.

## 2. Write the script

`bash $H new <name>` makes a small story that already works. Change `assets/script.txt` first:

```text
@ana high
1.0 ana | Did you lock the car?
3.0 ben | Yes.
```

- Lines of 1 to 7 words, as people talk, in the user's language. Cut every line that the picture already tells.
- Leave 0.3 to 0.6 seconds between lines. Before a punchline, leave a whole second.
- Names are lowercase and become files: `ana` speaks from `assets/ana.mp3`.

`bash $H voices <name>` makes `words.srt`, one word per subtitle, and prints when each line starts and ends.
Use those times for everything below, and run it again after each change.

**Voices.** hemo cannot speak. The command makes mumbles that hold the place, and the mouths follow them. Tell
the user so. When they give recordings, save one file per character as `assets/<who>.mp3`, each as long as the
film up to its last word and silent while others talk. Recordings are never overwritten. Write the real start and
end of each line into the script, as in `2.9-3.4 ben | Yes.`, so that the subtitles fit. Never clone a voice.

## 3. Plan the shots

One row per shot, before any code: from, to, who is in it, what happens, which face.

| Shot | For | `tall` |
|---|---|---|
| Wide | The start, and anything that moves | 2.5 to 3 |
| Close | One line, or a reaction | 1.3 to 1.6 |
| Very close | The punchline, once | 1.0 to 1.2 |

- A new shot every 1 to 3 seconds, cut at the start of a line or just before a reaction. No fades inside a scene.
- Show whoever matters, which is often the one who listens.
- Stay on one side of the two, so that the one on the left stays on the left. Look at the left one from the right
  (`yaw` 25 to 45), and at the right one from the left (-25 to -45).
- Every shot moves a little: 3 to 9 degrees of `yaw` per second. Circle all the way around once at most, and only
  when nobody has an important face to show.
- Use `room(tall, wide, aspect)` so that it also fits other shapes.

## 4. Stage it

- Two people who talk stand 1.1 to 1.4 meters apart, and turn 45 to 60 degrees toward each other: 52 on the left,
  -52 on the right. At 90 we lose half of the face.
- Keep the space between the camera and the faces empty. Houses, trees and cars go behind, at `z` -2.5 or less,
  unless the camera circles; then everything tall stays farther out than `away`.
- Indoors, use `f.room`. Keep the camera side free of tall furniture, and let people come and go through a door.
- Make them easy to tell apart: another color, and another hair or hat. Give everyone another `seed`.
- Things that matter to the story move through the picture where a wide shot sees them.

## 5. Act

- A face changes on the word that causes it, and the listener's face 0.2 to 0.4 seconds later. Hold each at least
  0.6 seconds. Use strong contrasts: calm to shocked, happy to bored.
- A gesture starts 0.1 to 0.2 seconds before its line. One per line is plenty; `rest` is fine.
- `to(t, 2.0) - to(t, 3.0)` switches something on and off again. Use `head` to look aside while the body stays.
- `squash: -0.05 * mouth.open` lets a body talk along. A start is a short jump: squash, `jump`, squash.
- Walk with `walked` in meters and `walking: 1.0`, facing the way they go, and bring `walking` back to 0.
- Nobody freezes. Whoever has nothing to do still looks at whoever speaks.
- They can sit, lie, fall, run and hold things (see `api.md`). Sit down over about 0.5 seconds, and let a fall speed up. An
  object that matters to the joke is in a hand where the camera sees it.
- Hits get `bang`, `dust` and a `shake` of 0.05 to 0.15 in the same frame, and `rush` for the shock. One big hit per
  story works better than many.

## 6. Look

`bash $H sheet <name>`, then `bash $H lines <name>`: one picture from the middle of each line. Check both:

- With the sound off, can you still tell what happens?
- Whoever speaks is in the picture with an open mouth, and the subtitle is theirs.
- Every face can be seen and is the right one; nothing stands in front of it, subtitles included.
- Nothing sticks into anything else. Feet are on the ground.
- The turn can be seen in a wide shot, and the last picture holds for at least a second.

Look at the cuts too: `still` just before and just after each one. Then export other shapes with
`out/<name>.exe --ratio 9:16,1:1,16:9 -o out/<name>.mp4` if the user wants them.
