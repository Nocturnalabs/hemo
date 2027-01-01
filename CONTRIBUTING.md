# Help keep hemo alive

Every size of help is welcome: a bug report, a clearer sentence, an example film, a whole new organ.
Issues and pull requests in English or Indonesian are both fine.

## Start

1. Fork this repo and clone your fork.
2. Install Blood 0.0.30, Clang 16+ and FFmpeg. On Windows, add Visual Studio Build Tools.
3. Create a branch, for example `git switch -c emoji`.
4. Make your change, check it, and open a pull request against `main`.

For a big change, open an issue first, so we agree on the direction before you write much code.

## Check before you send

```sh
blood check
blood lint
blood test --engine native
```

Prefer not to install anything? `docker build --target test .` runs the same checks that run on every
pull request. Those do not include `blood lint`.

## Put it in the right organ

| Change | Folder |
|---|---|
| Time, frames, scenes | `engine/heart` |
| Motion and easing | `engine/muscle` |
| Characters | `engine/bone` |
| Cameras and worlds | `engine/lung` |
| Shapes, color, pictures | `engine/skin` |
| Text, fonts, subtitles | `engine/voice` |
| Studio | `engine/eye` |
| Export and command line | `engine/vein` |
| Example films | `films/<film-name>` |

## Rules of the body

- `draw` may depend only on the frame number: no clock, no real randomness, nothing left over from an
  earlier frame. Frames are drawn in parallel and out of order.
- Bug fixes and new features come with a test in a `*_tests.blood` file in the same folder.
- Add a line to **Unreleased** in [CHANGELOG.md](CHANGELOG.md) when users will notice the change.
- The engine stays free of browsers and GPUs. Discuss new dependencies in an issue first.
- Example films use only pictures, fonts and sounds that you are allowed to share.

## Releasing (maintainers)

1. Raise `version` in `engine/package.blood` and the age in `README.md`.
2. In `CHANGELOG.md`, rename **Unreleased** to the new version and its date.
3. Commit, then push a tag with the same number:

```sh
git tag v0.2.0
git push origin v0.2.0
```

Once every check passes, the release page is published with that version's part of the changelog.

By contributing, you agree to share your work under the [MIT license](LICENSE).
