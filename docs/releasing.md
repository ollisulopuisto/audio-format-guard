# Releasing

One feed, `https://ollisulopuisto.github.io/audio-format-guard/appcast.xml`, serves releases and test versions. Pushing a tag builds, signs and publishes the app and then writes the feed.

| | Release | Test version |
|---|---|---|
| Tag | `v26.12.30.1` | `v26.12.02.2-test.1`: the release it builds on, then `-test.` and a number |
| Before the tag | change `version` in `build-app.sh`, and move the notes from `[Unreleased]` to a heading for that version | nothing: `version` stays |
| Release text | that version's section in `CHANGELOG.md` | what is under `[Unreleased]` |
| On GitHub | the latest release | a pre-release |
| Offered to | everyone | those who turned on "Offer test versions too" |
| Called | 26.12.30.1 | 26.12.02.2 test bc6fd10 |

A tag that does not match `build-app.sh`, or has no notes, stops the build. Tag a commit on `main`.

- **Build number.** `CFBundleVersion` is the commit's time in UTC (`YYYYMMDDHHMM`), and Sparkle compares only that. The newest commit wins, whatever its version says.
- **There is no way back.** Sparkle never installs an older build. A test version must read and write the same settings as the release.
- **A bad version.** Delete its release on GitHub, or edit it back to a draft: the feed is written again without it. Those who have it get the next version.
- **The feed keeps** ten releases and three test versions. A release is in it only if it carries `sparkle.json`, so versions up to v26.12.02.2 are not.

## Set up once

1. **The update key.** On a Mac, in the `bin` folder of [Sparkle 2.11.0](https://github.com/sparkle-project/Sparkle/releases/tag/2.11.0), make a key, export it and store it as the secret `SPARKLE_ED_PRIVATE_KEY`:

   ```sh
   ./generate_keys --account audio-format-guard
   ./generate_keys --account audio-format-guard -x afg-sparkle.key
   gh secret set SPARKLE_ED_PRIVATE_KEY --repo ollisulopuisto/audio-format-guard < afg-sparkle.key
   ```

   Put the file's content in the password manager and delete the file. Without this secret a tag does not build. The public half is derived from it at each build, so nothing is committed.

2. **The feed's address.** Run the Appcast workflow once by hand. It makes the `appcast` branch and then fails, because nothing serves it yet. Then turn on GitHub Pages for that branch (Settings > Pages > Deploy from a branch > `appcast`, `/ (root)`), and run the workflow again: it ends when the address answers.

3. **Notarization**, if wanted: the secrets `APPLE_ID` and `APPLE_APP_PASSWORD`. Without them the app is signed but not notarized, and the build says so.

## Check a new release

Install the version before it, choose Check for Updates… and let it install. The first real check is from the first version with an updater to the one after it.
