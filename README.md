# Scoreboard

A [Glasshouse](https://github.com/rorygallagher2024/glasshouse) add-on for
LG TVs: a card in a corner, over whatever is on screen, with today's matches
or a goal as it happens, sent by your Home Assistant.

![The board](docs/board.png)

![A goal](docs/goal.png)

- **The board.** A remote button set to open Scoreboard shows the matches
  Home Assistant last sent, grouped by league, with the score between the
  teams and a green dot on a match going on. A longer board turns its pages by
  itself. The same button pressed again, or Back, closes it.
- **A goal.** Home Assistant opens Scoreboard with a short card of its own,
  such as a goal, with the scoring side's number blinking.

Scoreboard fetches nothing from the internet. Everything it shows comes from
your Home Assistant, from whatever integration or sensor you choose, and its
terms are between you and it.

## What it needs

- Glasshouse with add-on API level 3, connected to Home Assistant over MQTT,
  with control on (Server tab).
- Its one permission, **Receive messages from Home Assistant**, which
  Glasshouse asks you to agree to when installing it.

## Setting it up

1. Install Scoreboard from **Apps → Add-ons** on the Glasshouse dashboard.
2. On the **Remote** tab, set a button to open Scoreboard.
3. In Home Assistant, import the blueprints below, or write your own
   automation that sends what is described under
   [What to send it](#what-to-send-it).

| Blueprint | What it does |
| --- | --- |
| [Football board](blueprints/football-board.yaml) | Sends today's matches in the leagues you pick, every ten minutes, when a sensor changes and when Glasshouse comes back online |
| [Goals](blueprints/goal-on-tv.yaml) | Opens Scoreboard on a goal in the leagues or teams you pick, with the scorer and the minute |

Both read one sensor per league whose `events` attribute holds the league's
scoreboard in the form ESPN's public scoreboard answers, such as a REST
sensor. [Import the board blueprint](https://my.home-assistant.io/redirect/blueprint_import/?blueprint_url=https%3A%2F%2Fgithub.com%2FKingcool88%2FGlasshouse-scoreboard%2Fblob%2Fmain%2Fblueprints%2Ffootball-board.yaml),
[Import the goal blueprint](https://my.home-assistant.io/redirect/blueprint_import/?blueprint_url=https%3A%2F%2Fgithub.com%2FKingcool88%2FGlasshouse-scoreboard%2Fblob%2Fmain%2Fblueprints%2Fgoal-on-tv.yaml).

## What to send it

Publish to `<topic prefix>/command/addon` (the prefix is on Glasshouse's Home
Assistant tab, `lgtv` unless changed). The board, kept for the remote button:

```json
{ "id": "scoreboard", "name": "board", "minutes": 30,
  "message": { "title": "Football today", "lines": [
    { "label": "Premier League · Brentford 1–4 Newcastle", "value": "73'" },
    { "label": "Premier League · Liverpool – Spurs", "value": "18:30" } ] } }
```

A card shown at once, such as a goal:

```json
{ "id": "scoreboard", "name": "goal", "open": true, "minutes": 5,
  "message": { "title": "Goal · Newcastle", "goal": "away", "seconds": 10, "lines": [
    { "label": "Premier League · Brentford 1–2 Newcastle", "value": "34'" },
    { "label": "Harvey Barnes", "value": "" } ] } }
```

- `lines`: each a `label` and a `value`. A label `Group · text` goes under the
  heading `Group`. A score in the text, `Home 1–0 Away`, puts the teams either
  side of it, as does `Home – Away` for a match not started. A value that is a
  minute (`67'`) or `HT` marks a match going on.
- `title`: the card's heading.
- `goal`: `home` or `away` to mark that side's number and team, or `true` for
  the whole score.
- `seconds`: how long the card stays, 3 to 60. Unless given, it stays as long
  as its pages take.
- Any `name` other than `board` can be used for a card opened with `open`.

Glasshouse keeps messages in memory only, so they are gone after it restarts:
the board blueprint sends the board again when Glasshouse comes back online.

## Settings

On the Glasshouse dashboard, under the add-on: lines a page (8), seconds a page
(7) and which corner the card is in.

## Building

```sh
npm i -g @webos-tools/cli
scripts/build.sh
```

To try it on a rooted TV:

```sh
scp dist/com.tvweb.addon.scoreboard_*_all.ipk root@<tv>:/tmp/
ssh root@<tv> /var/lib/tvweb/tvwebctl install-addon /tmp/com.tvweb.addon.scoreboard_<version>_all.ipk
```

A release `v<version>` matching `app/appinfo.json` builds the package and
attaches it to the release with its SHA-256.

## Licence

MIT
