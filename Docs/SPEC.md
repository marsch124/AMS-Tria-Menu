# AMS Tria Menu 0.4.8 (build 16, 17 Dec 2026) - Specification

## Purpose

AMS Triathlon Training runs on the Mac as an iPad app, and an iPad app cannot put anything in the menu bar. AMS Tria Menu is a separate, tiny Mac-only menu bar app (no Dock icon) that shows today's training session and the owner's Garmin Body Battery at a glance. It only reads. It never changes the plan. Bundle id: `com.schabbauer.AMSTriaMenu`. Apple Silicon, macOS 15 or later. It is installed directly on the Mac with `Tools/install.sh`.

## Menu bar item

Since 0.3 the item is ONE icon and nothing beside it (his own wish, with a picture of AMS Triathlon Training's app icon: "make it like this").

- The icon is the training wave, redrawn on the 24-point grid. Since 0.4 the menu bar wave has TWO blocks and a thin line (3 blocks and a bold line in 0.3 to 0.3.4; the path of the two-block wave is `M5.92 16.05 7.31 7.95h2.54l1.39 8.1h1.52l1.39-8.1h2.54l1.39 8.1`, stroke 1.5, round ends and joins). The item is 12 points long since 0.4.5 (`edgeRoom` 0; 18 from 0.4 to 0.4.4, `edgeRoom` 6; 28 points in 0.3 to 0.3.4); the Mac adds its own gap to a fixed length, so on screen it is 14 points wide at the Mac's gap of 2 and 20 at gap 8 (26 and 20 in 0.4 to 0.4.4; measured 8 Dec 2026). His pick, number 3 of four options in one picture.
- The app's own icon (the tile in Finder, the panel header and Settings: white wave on green, three blocks) did not change in 0.4. The library mark `trainingWave` ("Training wave", AMS-Icons) still has the three blocks of AMS Triathlon Training's app icon.
- Pale green (day `#35A882`, night `#8BE8C2`; day `#00875A` and night `#00C97B` in 0.3 to 0.3.4) while the app has a note that counts today; grey while it has none. Since 0.4.8 it is golden yellow (day `#9A7000`, night `#FFC933`, the "needs you" colour of AMS SimCard Menu) while there is no note and the reason needs the owner (`NoNote.needsYou`: `.updated` Triathlon was updated and must be opened once, `.notAllowed` the Mac does not let the app read the note, `.newer` the note is newer than this version); grey for `.missing`, `.notToday`, `.notInstalled`. Rule `WaveLook.of(hasNote:noNote:)` → green / needsYou / grey. It does not change with the session, and it is redrawn only when its look changes (it now also listens to `noNote`). Why 0.4.8: from 11 to 17 Dec 2026 the wave was plain grey for 6 days while Triathlon waited to be opened once after a TestFlight update; the reason was only in the diary and in the panel.
- Words under the pointer (hover and the accessibility label): with a note, the sessions and Body Battery as before; without one, the first line is `NoNote.hoverLine` (0.4.8): "Triathlon was updated: open it once", "Allow reading Triathlon's note in System Settings", "Update AMS Tria Menu", "Triathlon is not on this Mac" or "No note for today yet" (before 0.4.8 always the last). While golden, the accessibility label starts with "Needs you: ", so VoiceOver says it too (golden and grey differ only by colour).
- No number: Body Battery is in the panel and in the hover words.
- Resting the pointer on it says the sessions and Body Battery in words, for example "Run 45 min, to do · Swim 40 min, done" and under it "Body Battery 62".
- A click opens the panel.
- A right click or control-click is the "Peek" (since 0.4; before, it showed a short menu "Open Triathlon", "Refresh now", "Settings…"). From 0.4 to 0.4.2 there was no menu; 0.4.3 brings one back (below). At the right click: (1) the wave rolls once, a small ripple that runs through it, about 0.5 seconds; (2) the app asks for fresh numbers at once, exactly what "Refresh now" does (the waiting times do not count, even with "Open Triathlon quietly" off); (3) for 4 seconds, words stand beside the wave in the menu bar: the first session still to do today and the Body Battery number, for example "Run 45 min · 62" (invented). After 4 seconds the words fold away and the wave stands alone again (the item is 12 points long again; 18 from 0.4 to 0.4.4).
- The words before the dot: a session still to do, the first one: that session ("Run 45 min"); nothing left to do and at least one done: "Done"; a rest day or nothing planned: "Rest day"; no note for today: "No note yet". After the dot (a middle dot with a space on each side) the Body Battery number, or a dash ("–") when it is not known.
- A second right click while the words show starts the 4 seconds again.
- From 0.4.3 a right click also opens a short menu under the wave, while the Peek runs: (1) the Peek words in grey, not clickable, as "Run 45 min · Body Battery 62" (`triaMenuRightWords`); a line; (2) "Settings…" (`triaMenuRightSettings`, opens Settings); a line; (3) "Quit AMS Tria Menu" (`triaMenuRightQuit`, `NSApp.terminate`, a clean end, so the keeper does not reopen it). `StatusItemController.rightMenuTitles` holds the two clickable titles. A left click still opens the panel.
- Nothing was lost: "Open Triathlon" is the green button in the panel, Settings is the gear in the panel, and "Refresh now" is still a button in Settings (the right click refreshes too).
- In 0.1 and 0.2 the item was a mark with four faces (the sport's mark in its colour while a session was to do, a green tick when done, a moon on a rest day, a grey mark without a note) and the Body Battery number, or a dash, beside it.

## Panel

300 points wide, under the item. From top to bottom:

1. Header: the app tile (the white training wave on green; a white medal before 0.3.1), "AMS Tria Menu", the version, and a gear button for Settings.
2. "Today · Tue 1 Dec" (green heading). One row per session: the sport's mark, the sport with its length right beside it ("Run 45 min"), then a small filled pill "to do" in the sport's colour, or a green tick with "done", or grey "missed". Under that, the session's title in small grey words. A click on a row opens that session in AMS Triathlon Training with the link `amsworkoutsync://session/<key>`. A grey line under the rows says "Click a session to open it in Triathlon". A rest day shows one row with the moon and "Rest day".
3. If there is no note for today, grey words say why: "No note for today yet. Triathlon writes it when it opens.", or "AMS Triathlon Training is not on this Mac.", or that the Mac did not let the app read the note (allow it in System Settings, Privacy & Security), or that the note is newer than this version understands.
4. "Tomorrow" (blue heading): tomorrow's first session, for example "Bike, 1 h 10 min", or "Rest day". Missing when nothing is planned.
5. "This week" (purple heading): for example "40 min done of 3 h 35 min planned", and a slim purple bar filled to that share (done divided by planned, limited to 0 to 1; no bar when nothing is planned).
6. Body Battery card (pale pink `#F06AAB` by day, `#E35A9D` by night, filled, white words; `#EC4899` / `#E0408C` in 0.3.2, deep raspberry before; look C3 since 0.2). Top line: "Body Battery" with the number (24 points, bold) right beside it, and at the right the small words "watch synced 15:09" (full white, semibold; medium before 0.3.3; the watch's last sync; with the weekday, for example "watch synced Mon 15:09", when it was not today). Under it a curve as wide as the card, 74 points tall: today is a white line (2.2) with a dot at the newest reading and a soft white fill (28 %; 22 % before 0.3.2) under it down to the bottom line; yesterday is a thin dark plum line (1.3) with the word "yesterday". The curve runs from midnight to midnight; the bottom line is 0, the top 100; small marks and the figures 06, 12 and 18 under it are the hours (figures full white, medium weight, regular before 0.3.3; ticks white at 75 %; 85 % and 60 % before 0.3.2). It is only as fine as the watch's syncs. With no reading at all the curve is left out.
7. One full-colour green main button "Open Triathlon". It brings the Triathlon app to the front (`amsworkoutsync://today`).

There is no "done" button. Triathlon cannot log a session on the Mac (only the iPhone logs), so a click only opens the session.

## Where the figures come from

| Figure | Source | When read |
|---|---|---|
| Today's sessions, tomorrow, the week | The note `today-note.json`, written by AMS Triathlon Training 2.8 or newer in its own container on this Mac, each time it opens and when the plan changes | Once a minute |
| Body Battery now and today's curve | The AMS Garmin Bridge Board on this Mac, `127.0.0.1:7788/api/board` (the same numbers as the Board shows) | Every 30 minutes, and when the panel opens if the last answer is older than 5 minutes; "Refresh now" asks at once |
| Body Battery when the Board does not answer | The reading in Triathlon's note, small words "as Triathlon last read it" | With the note |
| Yesterday's line | As Triathlon read it (the same line as on its Body page); otherwise the app's own memory of yesterday | With the note |

- The note counts only on its own day (the Mac's time zone), so yesterday's session is never shown. A note written more than 36 hours ago is not used either.
- The note has a format number (1 at first). Unknown fields are ignored and missing ones are empty. A higher format number than the app knows means: show nothing and say so.
- If neither the Board nor Triathlon has a reading: a dash and the words "Garmin Board not answering".
- If the Board answers for today but has no reading yet (the watch has not synced since midnight): a dash and the words "no reading yet today". Yesterday's number is never shown as today's.
- Each answer makes the Board ask Garmin more than a dozen questions (the Board keeps its answer for 5 minutes). That is why the app asks only every 30 minutes: Body Battery changes only when the watch syncs.
- Triathlon's own reading (`garmin-body.json` beside the note) counts its times from 2001; the app turns them into the same count as the Board's. When that file is still yesterday's, its "today" curve is used as yesterday's line.
- The sport marks are AMS Triathlon Training's own marks from the central icon library (AMS-Icons package, pinned revision), so both apps show the same drawings.
- The app keeps its own memory of each day's curve, for the newest three days, on this Mac only. The fuller curve of a day wins.
- No Garmin key is stored in this app. The app never contacts Garmin or the internet. Nothing leaves the Mac.

## Open Triathlon quietly

Triathlon writes today's note only when it opens. A switch in Settings, "Open Triathlon quietly" (on at first), lets the app open it in the background: hidden, never in front, no window. The note is there a few seconds later.

- Opens Triathlon only when it is not running. It never closes, and never opens again, a Triathlon that is already running, whether in front, behind other windows or hidden (so it never touches one the owner opened himself).
- No note for today (each morning, or after midnight): open Triathlon hidden. If a try brings no note, wait 20 minutes before the next.
- While a session is still to do: again every 30 minutes (when Triathlon is not running). That way a session logged on the iPhone turns into the green tick.
- About 20 seconds after it opened Triathlon hidden, and once the note is written, the app closes that same copy again, but only while it is still hidden and not in front. If the owner brought it to the front in those 20 seconds, it is left open (diary: "Triathlon is in front now; left open"). If it did not close yet, it is left alone (diary: "Triathlon did not close yet; left alone").
- Nothing is opened while the screens sleep or the Mac sleeps; it waits until the Mac is awake.
- Stuck start (since 0.4.2): about once a minute the app asks the Mac whether each running Triathlon has finished starting (the Mac's "finished launching" signal). A normal start takes a few seconds. If the same process (same process number) is still not finished starting after 5 minutes (`StuckStart.limit`), counted only while the Mac is awake, the app ends it at once (force), because such a copy holds nothing yet. A sleep of the Mac resets the count to zero. If the process number changes, the count starts again for the new copy. A Triathlon that finished starting (in front, behind, hidden or asleep) is never touched. After ending it, the app opens Triathlon hidden again a few seconds later only when the switch is on and no fresh update waits (then the usual 20-second close follows); with the switch off it only ends the stuck copy. Diary: "Triathlon was stuck at its start for 5 min; ended it".
- Fresh update (since 0.4.4, rule `FreshUpdate`): the first start of a new TestFlight build of Triathlon shows TestFlight's own welcome page ("What to Test", `TFBetaLaunchHandle … Activating` in the Mac's log) and holds the app at its very first step (`_dyld_start`) until that page is closed. Opened hidden, the page never shows and the copy hangs (seen 7 Dec 2026: 2.36 (116) installed 14:33, opened hidden 14:36, his click → "not responding"; very likely also the 29 Nov case). So the app remembers, in its own settings (`triathlonBuildStarted`), the build number of the last Triathlon it saw running and fully started; the build in place is read from `WrappedBundle/Info.plist` (`CFBundleVersion`). While the build in place differs, it never opens Triathlon hidden — not at Refresh now or a right click either — and the panel's grey words become "Triathlon has a new version. Open it once with the green button below; after that the note comes back by itself." (`NoNote.updated`, only in place of "No note for today yet"). Once he has opened it (welcome page closed, start finished) the new build is remembered and everything runs as before. First run of 0.4.4 with nothing remembered: the build in place counts as started. Diary lines: "Triathlon was updated and has not started yet; not opening it hidden (he opens it once)" and "Triathlon build N has started once; opening it hidden is allowed again".
- Once all is done, or it is a rest day: the app leaves Triathlon alone.
- Nothing is done when Triathlon is not on the Mac.
- "Refresh now" (the button in Settings, or the right click on the wave, the Peek) asks at once: only the waiting times (20 and 30 minutes) are skipped, even with the switch off. It also does not open Triathlon while it runs or while the Mac sleeps.
- With the switch off, the grey wave and the words "No note for today yet" stay until the owner opens Triathlon himself.
- Settings lines under the switch: "Triathlon writes today’s note only when it opens. With this on, AMS Tria Menu opens Triathlon in the background, hidden and never in front, when there is no note for today, and again every 30 minutes while a session is still to do. It closes it again once the note is written." and "It never touches a Triathlon you opened yourself, and waits while the Mac sleeps. A Triathlon stuck at its start for 5 minutes is ended (it holds nothing yet) and, with this on, opened again. With this off, the wave stays grey until you open Triathlon yourself." (Before 0.4.2 the second line had no middle sentence.)
- Consequence: while the owner has Triathlon open himself, a session logged on the iPhone shows as the green tick once Triathlon is in front again (Triathlon writes its note when it comes to the front).

Why (27 Nov 2026): until 0.4, every 30 minutes the app politely closed a hidden, still-running Triathlon and opened it hidden again. The Mac puts a hidden Triathlon to sleep (for example with the lid closed); a sleeping Triathlon cannot answer the request to close. The request waited, and when the owner clicked Triathlon at 11:50 it woke up, carried out the waiting request first and closed at once, so Triathlon "did not respond".

## First start

Nothing to set up. On 26 Nov 2026 the installed app read Triathlon's note without any question from the Mac (both apps are signed by the same developer team). Should the Mac ever ask whether "AMS Tria Menu" may access data from other apps, Allow is the answer. If it was refused, the panel says so, and it can be allowed in System Settings, Privacy & Security. The read never happens on the main thread, because it waits while such a question is up.

## Settings window

440 points wide. Three tabs: "Settings", "How it works", "What's new". At the bottom of every tab: "Version 0.4.8 (16)", "Quit AMS Tria Menu", and the full-colour "Done" button. Escape also closes the window.

- Settings: "Open at login"; "Open Triathlon quietly" with two lines of explanation; the section "Where the figures come from" with two status lines (today's note: when Triathlon wrote it; Body Battery: from the Garmin Board, when the watch last synced).
- How it works: a picture guide to the whole app (12 parts, 6 with a picture), including the section "Signs in this app" (20 signs: every mark and colour with its meaning). See "How it works (the guide)" below. The words are in `App/Sources/Guide.swift`.
- What's new: every version, newest first.

## Keeper and only one copy

- Open at login uses the "keeper": a LaunchAgent, `com.schabbauer.AMSTriaMenu.keeper`. It opens the app at every login and again after an unexpected stop, but not after Quit (a clean end). The switch also puts the app in the Mac's own login list (`SMAppService.mainApp.register()`), so the Mac opens it at login; the keeper covers the restart after an unexpected stop. "Open at login" starts off: it is on only after the owner switches it on in Settings or `--open-at-login on` is used. `Tools/install.sh` does not switch it on; it only starts the app under the keeper when the switch is already on. A copy opened by hand gives way to the keeper while "Open at login" is on and the app sits in an Applications folder. A copy opened with `--plain` never hands itself over.
- Only one copy of the app runs: the copy that started first stays. Same start time: the smaller process number counts as earlier.

## Place in the menu bar

A new menu bar item can land behind the notch when the bar is full. At first start the app picks a place in sight: 236 points from the right edge. If the Mac saves a place above 1000 (the far-left group) and the item has been out of sight for 10 seconds, the app puts it back at that home place.

## How it works (the guide)

Since 0.4.7 (his rule of 27 Nov 2026: pictures and short lines, no paragraphs). Recipe of AMS SimCard Menu 0.4/0.4.1.

- 12 parts: What this app is for, The menu bar*, The panel*, Today's sessions*, When there is no note*, Tomorrow and this week*, Body Battery*, Where the figures come from, Open Triathlon quietly, Settings, First start, Good to know: the limits (* = with a picture). Before 0.4.7: the same 12 parts, all paragraphs, no picture.
- A part = title, one picture (day or night, following the Mac's look) and 3 to 8 lines of one sentence each. Pictures are the real screens drawn by the app's own picture mode (`--snapshots <folder> --scale 3`) with invented values; `Tools/guide-pictures.py` cuts them (boxes in points) into `App/Resources/Guide/guide-<name>-day|night.png` at 3 pixels a point (12 files, about 1 MB). Run it after a change to a screen, then `xcodegen generate`.
- Numbered circles (`GuideMark(n, x, y)` in the picture's own points; black by day, white by night); the lines that belong to a circle start with the same number, the others with a dash. The circle is the sign "Numbered circle" in Signs in this app.
- A click on a picture opens the part bigger in its own window (`GuideViewer`: picture up to 1.5 times, lines beside a tall picture or under a wide one; Done and Escape close it). Under each picture a small capsule "Click to see it bigger" says so. The size rule is `GuideZoom` in Core (tested: 1.5 with room, smaller to fit, never under half).
- Identifiers: `guidePage`, `guidePart-<title>`, `guidePicture-<name>`, `guideViewer`, `guideViewerDone`, `guide-course`, `signs`.
- Details that left the guide (they live here and in the sections above): the right-click menu (grey Peek words, Settings…, Quit AMS Tria Menu); that "Rest day", "Done" and "No note yet" are the Peek words for those states; the weekday before "watch synced" when the reading is not from today; the 36 hour limit of a note; the Board is asked every 30 minutes and on opening the panel when the last answer is older than 5 minutes, because one answer costs about 17 Garmin calls; "as Triathlon last read it" and "Garmin Board not answering"; yesterday's line from Triathlon or the app's own 3-day memory; the 20 minute wait after a try without a note; that the panel is 300 points wide and the tile keeps three blocks while the menu bar wave has two; that the Mac may ask once for access to other apps' data (answer Allow); the keeper after an unexpected stop but not after Quit; "Refresh now" also lets Triathlon write its note afresh.
- Check hook: `--guide-check` prints missing guide pictures and the number of parts.

## Colours and signs

Each colour or mark means one thing:

- Green heading: today. Blue heading: tomorrow. Purple heading and slim purple bar: this week.
- Pink: Body Battery. White line with a dot: today so far. Thin dark plum line: yesterday.
- Pale green wave in the menu bar: the app has today's note. Grey wave: no note for today yet; it comes by itself. Golden wave (0.4.8): you have to do something (open Triathlon once after an update, allow reading its note, or update this app); point at it to see which.
- Words beside the wave for 4 seconds: you right-clicked (the Peek); the next session and Body Battery, for example "Run 45 min · 62"; they fold away by themselves.
- A sport's colour (in the panel's rows): that sport.
- Green tick: done. Nothing else is ever a tick.
- Grey: nothing to do or nothing known. Never red.
- Full-colour button: the main thing to do on that screen.
- A dash in place of a number: Body Battery is not known.
- Small black or white capsule under a guide picture: a click shows the picture bigger.
- Numbered circle (black by day, white by night) in How it works: the number of the line that explains that place on the picture.

## What is remembered

On this Mac only: the switches "Open at login" and "Open Triathlon quietly", the app's own memory of the newest three days' Body Battery curves, and the saved menu bar place.

## What is tested

Fifteen small rule tests: fourteen in `Core/Tests/TriaMenuCoreTests/RulesTests.swift` and one (`testGuideZoomIsOneAndAHalfWithRoomAndShrinksToFitButNotUnderHalf`, 0.4.7) in `GuideTests.swift` (all values invented), run with `swift test --package-path Core`:

- reading the note (format, unknown fields, newer format, only its own day, 36 hours);
- the words (session lengths, hover text, "watch synced" with and without the weekday);
- Body Battery from the Board, from Triathlon, waiting for the first sync of the day, or none; yesterday from Triathlon or from the app's memory; times counted from 2001; the three-day memory;
- the curve positions across the day;
- the quiet opening rule with its numbers (20 minutes, 30 minutes, 20 seconds; never while Triathlon runs, never while the Mac sleeps, close only its own hidden copy);
- the stuck start (`testStuckStartEndsOnlyACopyThatNeverFinishesStarting`): only a copy that is still starting after 5 minutes awake is ended; a copy that finished starting, a sleep, or a new process number is not;
- the fresh update (`testNoHiddenStartRightAfterAnUpdate`): a new build not yet started blocks the hidden start, also at Refresh now; unknown builds never block; the panel words change only in place of "No note for today yet".
- the keeper's start order, the place repair and the one-copy rule;
- the wave's look (`testWaveLookNeedsYou`, 0.4.8): green with a note, golden for updated / not allowed / newer, grey otherwise, and the hover line for an update;
- the size of the bigger guide picture (`GuideZoom`).

There is no screen-test target in this app; the guide is checked with `--guide-check` (all pictures present) and the pictures of `--snapshots` (including `guide-viewer-day|night.png`).

## Not in the app

- No "done" button on the Mac.
- No notifications.
- No graphs window.
- No changes to the plan: the app only reads.

## Version history

- 0.4.8 (16), 17 Dec 2026: golden wave when the owner has to act (`WaveLook`, `NoNote.needsYou`, `NoNote.hoverLine`, `Palette.needsYouNS`). Before: grey for every "no note" reason, the hover always "No note for today yet"; 11 to 17 Dec 2026 the wave sat grey 6 days after a Triathlon update. Now: golden for updated / not allowed / newer, grey otherwise; hover says what to do. Guide part The menu bar: 6 numbered places (5 before; the snapshot strip has the golden wave third). Signs: 20 (19 before). New test `testWaveLookNeedsYou`. `--read` prints `wave: green|needsYou|grey`.
- 0.4.7 (15), 15 Dec 2026: How it works rebuilt as a picture guide (see "How it works (the guide)"). Before: 12 parts, all paragraphs. Now: 12 parts, 6 with a picture of the real screen by day and night, 3 to 8 one-sentence lines each, numbered circles, a click shows a picture bigger. Signs in this app: 16 before, 19 now (dash, capsule, numbered circle). `--snapshots` takes `--scale`; new hook `--guide-check`. No change in behaviour, panel or colours.
- 0.4.6 (14), 8 Dec 2026: How it works starts with one line, "Course: learn it with a practice screen" (identifier `guide-course`), which opens the course in the browser: https://claude.ai/artifact/AeJFiT6ye2k7Kg38fJ4bMw. No new marks or colours.
- 0.4.5 (13), 8 Dec 2026: the menu bar item is narrower. Before: length 18 points (wave 12 + `edgeRoom` 6); the Mac adds its own gap to a fixed length, so 26 points wide on screen at gap 8 and 20 at gap 2, more empty space than any other icon (he said it "takes too much space"). Now: `edgeRoom` 0, length 12, so 14 points wide at gap 2 (set on his Mac 8 Dec) and 20 at gap 8; 6 points narrower, also with the Peek words. The wave is drawn as before (two blocks, thin pale-green line). Review: the wave's line ends 0.3 point inside the item at both sides (corners 0.93 to 11.07 of 12, half stroke 0.63), so nothing is clipped; the roll moves corners only up and down; click target, popover anchoring (`button.bounds`) and `keepInSight` do not depend on the length. No new test (13 rule tests as before). No new marks or colours. The guide's What's new and this specification describe it.
- 0.4.4 (12), 7 Dec 2026: bug fix. Before: after a TestFlight update the app opened the new Triathlon hidden; its first start waits on TestFlight's welcome page, which a hidden app never shows, so it hung ("not responding" at his click, 7 Dec 14:36); the 5-minute stuck rule ended it and opened it hidden again, into the same wait. Now: no hidden start until the new build has started once; the panel asks him to open it once. Also looks for "/Applications/AMS Triathlon Training.app" first.
- 0.4.3 (11), 30 Nov 2026: a right click opens a short menu with the Peek: the Peek words in grey, "Settings…", "Quit AMS Tria Menu" (his ask: every menu bar app ends its right-click menu with Quit and its name). Before: the right click was only the Peek; Quit was only in Settings.
- 0.4.2 (10), 30 Nov 2026: bug fix. Before: on 29 Nov at 16:15 TestFlight installed Triathlon 2.24 and the Mac started Triathlon in the same second; that copy got stuck at its very first step for 17 hours (30 Nov 09:26: "You can't open the application "Triathlon" because it is not responding"); the app never touches a running Triathlon, so it took the stuck copy for a running one: no note for 29-30 Nov, the wave stayed grey. Now: about once a minute the app checks whether a running Triathlon has finished starting; if the same copy is still starting after 5 minutes (`StuckStart.limit`) while the Mac is awake, the app ends it at once (nothing is lost, it holds nothing yet). Time counts only while awake; a sleep starts the count again. With "Open Triathlon quietly" on, it opens Triathlon hidden again a few seconds later (and closes that copy again after about 20 seconds, as before); with the switch off it only ends the stuck copy. The second Settings line under the switch has a new middle sentence about this. New diary line: "Triathlon was stuck at its start for 5 min; ended it". New test: testStuckStartEndsOnlyACopyThatNeverFinishesStarting. Unchanged: a Triathlon that finished starting (in front, behind, hidden, asleep) is never touched; all opening times and waiting times; the Peek and "Refresh now". No new marks or colours, no change in look. The guide, What's new and this specification describe it.
- 0.4.1 (9), 27 Nov 2026: bug fix. Before: every 30 minutes a hidden, still-running Triathlon was closed politely and opened hidden again; a sleeping hidden Triathlon kept the close request waiting and closed when the owner clicked it (27 Nov, 11:50). Now: the app opens Triathlon only when it is not running, never closes a running Triathlon (in front, behind or hidden), closes its own hidden copy about 20 seconds after opening once the note is written (left open if it came to the front; left alone if it did not close yet), and does not open Triathlon while the screens or the Mac sleep (before: it could try while half awake, and the try failed). Unchanged: open when there is no note, again every 30 minutes while a session is to do, wait 20 minutes after a try with no note, the switch, and Peek and "Refresh now" skipping only the waiting times (they also do not open Triathlon while it runs or the Mac sleeps). The two Settings lines under the switch are rewritten. New diary lines: "Today's note read; closing the hidden Triathlon again", "Triathlon is in front now; left open", "Triathlon did not close yet; left alone"; the line "Triathlon runs hidden; closing it and opening it hidden again for a fresh note" is gone. No new marks or colours, no change in look. The guide, What's new and this specification describe it.
- 0.4 (8), 27 Nov 2026: the menu bar wave has two blocks and a thin line (stroke 1.5) in a paler green, `#8BE8C2` by night and `#35A882` by day (his pick, number 3 of four); three blocks, a bold line and `#00C97B` / `#00875A` before. The item is 18 points wide (28 before). A right click or control-click is now the Peek instead of the short menu: the wave rolls once (about 0.5 seconds), fresh numbers are asked for at once, and for 4 seconds words stand beside the wave ("Run 45 min · 62"; "Done", "Rest day" or "No note yet" in the other cases; a dash when Body Battery is not known). "Open Triathlon" is the panel's green button, Settings the panel's gear, "Refresh now" a button in Settings. The check notification `com.schabbauer.AMSTriaMenu.showRightMenu` is now `com.schabbauer.AMSTriaMenu.peek` (it does what a right click does). The app's own icon is unchanged. The guide, Signs in this app, What's new and the course describe it.
- 0.3.4 (7), 26 Nov 2026: words only, no change in behaviour. The guide's First start said "Open at login" is on after install; it starts off. The guide's Settings paragraph now says the app is in the Mac's login list and the keeper restarts it, and names the "Refresh now" button. The guide and this specification both say the Board asks Garmin "more than a dozen questions" per answer (the guide said "a good dozen", this said "about 17"). This specification no longer says the Mac's login list is unused, gives the night green as `#00C97B` (was `#01C97B`), and carries the right version in its title and in the Settings line (both said 0.1).

- 0.3.3 (6), 26 Nov 2026: the Body Battery card is a bit paler pink still, `#F06AAB` by day and `#E35A9D` by night (his ask; `#EC4899` / `#E0408C` in 0.3.2). So the white words stay easy to read, the small words at the right of the card are semibold (medium before) and the hour figures 06 / 12 / 18 are medium weight (regular before). Nothing else changed.
- 0.3.2 (5), 26 Nov 2026: the Body Battery card is a lighter, brighter pink, `#EC4899` by day and `#E0408C` by night (his ask; deep raspberry `#C21E6E` / `#B81868` before). The small words at the right of the card and the hour figures are full white (88 % and 85 % before), the hour ticks 75 % (60 % before), and the soft fill under today's line 28 % (22 % before). Nothing else changed.
- 0.3.1 (4), 26 Nov 2026: the app icon and the tile in the panel and in Settings are the white training wave on calm green `#00875A` (his yes; a white medal before). White on green, not green on dark teal like AMS Triathlon Training's icon, so the two apps can be told apart. Made by `Tools/make-icon.py` and `Tools/mark-outline.swift` from the same points as the library mark `trainingWave`.
- 0.3 (3), 26 Nov 2026: the menu bar item is one icon, the training wave (green with today's note, grey without); the changing mark and the Body Battery number left the menu bar. The rule for the mark's faces and its test were removed (nine rule tests). The wave was added to AMS-Icons as `trainingWave`; the package pin moved to 58433eb.
- 0.2 (2), 26 Nov 2026: the Body Battery card in look C3 (his pick from one picture with numbered options; he kept the menu bar item and the session rows as they were): number beside the name, wide curve with a soft fill under today and the hours 06, 12, 18. In 0.1 the number stood large on the left with a small curve (150 by 62 points) beside it.
- 0.1 (1), 26 Nov 2026: first version.

## Checks from outside (for whoever maintains it)

- `--snapshots <folder>`: pictures of every screen with invented values, by day and by night.
- `--read`: prints what the app reads right now (green or grey wave, Body Battery, the note's day and states, the Body Battery source). Opens nothing.
- `--snapshots <folder> --scale 3` (0.4.7): the same pictures at 3 pixels a point (used by `Tools/guide-pictures.py`).
- `--guide-check` (0.4.7): prints missing guide pictures and the number of parts, then quits.
- `--refresh`: tells the running copy to do "Refresh now".
- `--open-at-login on|off|status`.
- `--right-menu-items` (back in 0.4.3): prints the clickable titles of the right-click menu, then quits.
- Notifications the running copy listens to: `com.schabbauer.AMSTriaMenu.togglePanel`, `.openSettings` (object: a tab's title, or "end"), `.peek` (the Peek alone), `.showRightMenu` (the Peek and the right-click menu, closed again after 4 seconds; back in 0.4.3), `.refresh`, `.openFirstSession`.
- A short diary of what the app did is kept in `~/Library/Logs/AMS Tria Menu/diary.log` (times and steps, no training or health figures). Since 0.4.2 it also has: "Triathlon was stuck at its start for 5 min; ended it". Since 0.4.1 it also has: "Today's note read; closing the hidden Triathlon again", "Triathlon is in front now; left open", "Triathlon did not close yet; left alone" (the line "Triathlon runs hidden; closing it and opening it hidden again for a fresh note" no longer occurs).
