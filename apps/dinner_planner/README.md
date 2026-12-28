# Dinner Planner, the phone app

The recipe site shows recipes to anyone. This Android app holds the part that is yours: which
dinner is on which night, who cooks it, and reminders on the nights you cook. Two phones can share
all of that, and none of it is written to the repository.

- **Tonight**: what is for dinner, who is cooking, one button to open the recipe in the site's
  kitchen page, and "What it needs" to check the fridge. A new phone also gets a **Start here**
  card: five first steps that tick themselves off from what the phone already holds. Skip hides
  it; Settings brings it back. The card says when to start cooking, "Not tonight" calls the night
  off, and once dinner time has come it asks how the dinner was, with five stars. With nothing
  planned it offers "What can I make with what's here?". A line under "Coming up" counts the
  dinners eaten at home this week and how many of them this phone's owner cooked.
  A tap on the dinner's photo opens it large, to look closer with two fingers; in the list of
  dinners to pick from, the same tap on a small photo does it, with "Pick this dinner" under it.
- **Week**: the next fourteen days. Tap a day to pick dinner, tap a name to say who cooks. "Fill
  the empty nights" drafts a dinner and a cook for each empty night of the coming week, to look
  over and take with one tap ("A drafted week" below). The playlist button adds the dinners from
  the site's weekly plan to the empty days.
- **Picking a dinner**: the list opens with three suggestions for the week as it stands, each
  with its reason: how the two of you rated it on the recipe site, what it shares with dinners
  already planned (so the other half of the sour cream gets used), and whether the week is short
  of that kind of dinner. One row of chips narrows by kind; the search looks at names and
  ingredients and forgives a typo (`lib/data/suggest.dart`).
- **Extras**: the plus button puts things no dinner asks for on the same list (milk, coffee,
  foil). They sort into sections, tick, and learn a store's order like everything else, and the
  ones bought before are offered again with a tap.
- **Reminders** on your nights: the evening before, that morning, and when to start cooking. Each
  says what there is to do and has buttons that do it ("Reminders that do the next thing" below).
  Times are in Settings. When Android is not letting the app notify (never asked, refused, or
  switched off in the phone's settings), nothing fails: reminders are set and never seen. So the
  app checks each time it comes to the front and says "Reminders are off" on Tonight, with one
  button that asks Android again, or opens Android's page for the app once it has stopped asking.
  A night the other phone hands you gets its reminders without you opening
  the app.
  They are set as exact alarms (`USE_EXACT_ALARM`, granted at install with no prompt): Android
  delivers any other kind up to an hour late when it was set hours ahead. Google Play allows that
  permission only for alarm and calendar apps, so a Play listing would have to argue the case or
  switch to asking the owner.
- **Shop**: what the planned dinners need, added up into one list, by section. Tap a line when it
  is in the house; tap the tag to record what you actually buy for that ingredient: the brand or
  the name on the shelf, the packet size (the list then says how many packets), its section, and a
  note on where it is in each store. Amounts read the way a store sells things ("Amounts in what
  the store sells" below): ounces where the recipes said cups, pounds at the meat counter. All of it is shared, so one of you can tick things off in the
  store while the other watches. The list copies as plain text. Press and hold a line to say the
  house always has it: no dinner asks for it again, until you tap it the day it runs out.
- **Scan**: point the camera at a packet's barcode and the name, brand and size fill themselves in
  ("Scanning a packet" below). Say once which ingredient a packet is; after that scanning it
  ticks the line. The camera stays open for the next packet, so a full cart or a pantry shelf is
  one go, and a number the camera will not read can be typed. Where a barcode says nothing, the
  words on the label are read instead ("Reading a label" below).
- **Stores**: add the stores you use, and tap one when you walk in. The list switches to the order
  you walk that store, which it learns from the order you tick things in ("The order of a store"
  below).
- **Sharing**: one phone taps "Start sharing" and shows a QR code; the other taps "Scan the other
  phone's code" (or "Join with a code" and pastes it).
- **Notes**: "Add a note" under tonight's dinner, or in "What it needs", keeps a line on that recipe
  ("make extra sauce next time"). Tap a step's number first and the note belongs to that step
  ("garlic salt goes in here"); the step is read back before you type. A recipe can carry one note
  of its own and one per step. The other phone sees them, a linked kitchen screen shows each one on
  its step, and they wait there until someone deletes them or the recipe is fixed at a computer
  ("Notes that wait for a fix" below). While cooking, "+ Note on this step" on the recipe's own
  page opens the app on that step with the keyboard up, and Save goes back to the recipe.

## What is in the house

`lib/core/pantry.dart`. Nobody keeps an inventory, so the app keeps one from what it is told
anyway. `in/<ingredient>` is the day an ingredient last came into the house: the day its line was
ticked on the list, "All here" was tapped on a reminder, a packet no dinner was waiting for was
scanned at home, or someone tapped it on the "What's in the house" page (the fridge button on the
Shop tab). Both phones share it, so what one of them buys the other one has.

From that day the app works out whether it is still there. Each section keeps for so long
(`keepsDays`: meat three days, produce a week, dairy twelve days, the cupboard for months). A
dinner uses up the fresh things it asks for (`usedUp`: meat, produce, bread, deli, cans), so the
beef bought for Monday is not there for Thursday, while the tub of sour cream is. It is a guess,
and the app treats it as one:

- **The shopping list** sets such things apart as "Probably in the house": not on the list to buy
  and not ticked. A tap says "seen it" and ticks it for that dinner; the cross says it is gone,
  which puts it on the list for every dinner that was counting on it.
- **The evening reminder** says "Check you still have the sour cream" in place of "Still to get".
- **"What can I make with what's here?"** is on the Tonight card when nothing is planned, and is
  the first chip in the picker: every recipe, the least to buy first, each saying what it still
  needs. Until someone has ticked or said anything it says so and offers the page to say it on.

## Reminders that do the next thing

`lib/core/nudges.dart` writes them; nothing is asked of the cook that the phone already knows.

- **The evening before** names the meat or fish to move out of the freezer and what is still to
  get: everything the recipe needs that is not ticked as in the house, staples left out. "All
  here" ticks the lot; "Open the list" opens the Shop tab.
- **That morning** says when to start, repeats what is still frozen or missing, and has "Not
  tonight".
- **Time to start** is counted back from when the household eats (Settings, "Dinner on the
  table") by how long the recipe takes, plus ten minutes. Tapping it opens the recipe. The times
  come from `data/source/recipe_times.json` (`scripts/recipe_times.py` reads them off each recipe's
  HelloFresh page; a wrong one is corrected by hand there). A recipe with no time counts as forty
  minutes.
- **How was it?** comes an hour after dinner time, quietly, to both phones: "Loved it", "It was
  fine", "Not again".
- **Dinners for the coming week** comes on the evening the plan is two days from running out, and
  then at most every three days: "Use these" or "Change".
- **Things to buy** comes the morning after the coming week's dinners need something that is not
  in the house, to both phones, and then at most every three days while there still is: how many
  things, for how many dinners, and the first day one is needed. "Open the list" opens the Shop
  tab. Tonight's dinner is left to the cook's own reminders.
- **Timer done** rings a timer started on the recipe page ("A timer that rings with the screen
  off" below).

Every button brings the app to the front, where the tap is carried out and shown with Undo.
Nothing is changed in the background, where it could collide with the open app.

## A timer that rings with the screen off

The recipe page's own timers stop when the phone sleeps or the page is left. When the app opened
the page (`kitchen.html?app=1&ring=1`), starting a timer there also opens
`dinnerplanner://open/timer?id=..&end=<ms>&label=..&slug=..`: the app sets an exact alarm for that
moment on its loudest channel ("Kitchen timers"), shows "Rings at 5:42 pm" for a second, and puts
itself back behind the browser. "+1 min" and "Cancel" on the page send the same link again (an
end of 0 stops it). Tapping the notification opens the recipe. Settings, "Ring recipe timers on
this phone", turns the hand-over off; the page's own timers work as before either way.

## Tonight on the home screen

A widget (long-press the home screen, Widgets, Dinner Planner): tonight's dinner, who cooks, and
when to start, and a tap opens the app. Android draws it, not the app, so the app writes down the
two lines for each of the next eight days (`lib/core/glance.dart`, kept under `dp.glance` in the
settings file plain Android code can read) and `DinnerWidget.kt` shows today's. Android redraws it
every half hour, which is what moves it on at midnight; the open app asks for a redraw whenever
the plan changes. A change that arrives while the app is shut shows within half an hour.

## Asking for a recipe from the phone

Open a recipe's page in the browser (or the HelloFresh app), tap Share and pick "Ask for this
recipe". `ShareActivity.kt` notes the link and opens the app, which keeps it as `ask/<id>`, shared
by both phones and listed in Settings under Recipes until it is taken back or added. Adding it is
a job for a computer: `python scripts/house_notes.py` lists the links under the notes, and once
the recipe is in `data/source/recipes.json` (with its time and step photos),
`python scripts/house_notes.py --done ask/<id>` clears it from both phones.

## A night off

"Not tonight" (the Tonight card, or the morning and start reminders) asks one thing: leftovers,
eating out, or just not cooking. The dinner that was planned moves to the next night with nothing
on it, along with everything already ticked for it, and with its cook when that night has none.
The night itself is kept as `off/<day>`: no reminders, nothing on the list, and a drafted week
leaves it alone. Undo puts all of it back; picking a dinner for the night puts the night back on.

## A drafted week

`lib/data/autoplan.dart`. For each empty night from tomorrow through seven days on, the draft
takes the recipe the picker's own scoring likes best for the week as it then stands, so the week
shares what it buys. It passes over anything cooked in the last two weeks, a near twin of a
dinner already in the week (the chicken and the beef version of one dish), and a third dinner of
one kind. Cooking is shared evenly. After two weeks of history it follows the household: a
weekday that has had no dinner in a month of them stays free, and each night goes to whoever
usually cooks that weekday.

## Always in the house

Salt, pepper, oil, butter, sugar and flour are taken to be in every kitchen
(`usualStaples` in `lib/core/shopping.dart`); the household adds its own by holding a line on the
list, or with the switch in the "what you buy" sheet. A staple is kept as `have/<ingredient>` and
is never on the list for a dinner, nor called missing by a reminder. Tapping it under "Always in
the house" the day it runs out puts it on the list until it is bought.

## How was it?

An answer is this phone's owner's rating of the recipe, 1 to 5. It goes to the recipe site the
way the site's own kitchen page sends one: a message on the topic named in the site's
`data/source/kitchen.json`, which the hourly job folds into `data/source/recipes.json`. From there
it is the same rating the picker's suggestions and the drafted week already read. That topic is
public, so only the recipe, "pink" or "blue" and the stars are sent, never the household's names.
A rating not yet seen in the site's data is sent again every four hours for about three days.

## Backup

Android's own backup keeps what the app holds (`android:allowBackup` and the two rule files under
`android/app/src/main/res/xml/`), in the owner's Google account when the phone has backup turned
on, and in a phone-to-phone transfer. A replaced or reset phone that restores it comes back with
its plan, list, stores and sharing code. It is a copy of one phone: do not restore it onto a
second phone while the first is still in use, because the two would answer to the same name.
Checking it on a phone: `adb shell bmgr backupnow dev.dinnerplanner.dinner_planner`.

## Linked kitchen screens and computers

The site's kitchen page (`house.js`) and `scripts/house_notes.py` can join the household's topic as
listeners, with the same code. Their device ids start with `show-`: the phones send them the plan
but never count them as "the other phone". The script keeps the code in `private/house.json`,
which git ignores.

## Notes that wait for a fix

A note is a request to change the recipe, written where the cooking happens and kept until the
recipe says it. At a computer with this repository:

1. `python scripts/house_notes.py --wait 60` lists every note with the step it is on (open the app
   on a phone to hurry it). The first time, `--link` asks for the household code from Settings.
2. Work each note into `data/source/recipes.json`, rebuild, test and push as for any recipe edit.
3. `python scripts/house_notes.py --done <recipe slug>` clears that recipe's notes on both phones
   (or pass one note's key to clear just that one).

A note on the whole recipe is kept as `note/<slug>`. A note on a step is kept as
`note/<slug>/<step id>`, where the id is made from the step's own words (`stepId` in
`lib/core/plan.dart`), and its value starts with how the step began. So a note stays on its step
when other steps are added or reordered, and when the step itself is rewritten the note is still
shown, with the old opening words, under "a step that has changed since".

Clearing a note is the only thing the script ever writes. A phone that was not around while the
relay held that message hears it from the other phone some hours later, and the script sends it
again each time it runs for two weeks.

## What is stored where

| What | Where |
|---|---|
| Recipes, photos, the kitchen page | the recipe site (public; set its address in Settings) |
| Dinners by day, who cooks, nights off, the two names, notes on recipes | each phone, and the relay messages between them |
| What the house always has, and what was bought or said to be there lately | each phone, and the relay messages between them |
| Which version of the app each phone runs | each phone, and the relay messages between them |
| The links of recipes asked for from a phone | each phone, and the relay messages between them |
| How each of you rated a dinner | the recipe site (sent as "pink" or "blue", without names) |
| What is in the house for which dinner; what you buy for each ingredient, its packet size and section; the stores, and where things are in each | each phone, and the relay messages between them |
| Which barcode is which ingredient | each phone, and the relay messages between them |
| The extras the household buys, and which are on the list | each phone, and the relay messages between them |
| Which person this phone belongs to, reminder times and dinner time, which store it is in right now, a USDA key | this phone only |
| A photograph of a label, until it has been read (then deleted); camera frames are read and not kept | this phone only |

## How two phones stay the same

The shared state is a flat map (`cook/2026-11-19` -> `blue`), newest write wins
(`lib/core/sync_core.dart`). Phones exchange writes as messages on an [ntfy](https://ntfy.sh) topic
with a random 128-bit name that only the sharing code carries. ntfy.sh keeps a message about twelve
hours, so every message also carries a digest of the sender's whole state; a phone that hears a
digest unlike its own re-sends what the other may be missing, every six hours until they match.
The open app checks every twenty seconds; a background task checks about hourly.

Messages are readable text on the relay ("Sam cooks tomorrow" plus one machine line). Anyone who
has the code can read and write the plan, so treat the code like a house key. For a relay nobody
else runs, start ntfy on a machine of your own and choose "Start on my own server":

```yaml
# docker-compose.yml
services:
  ntfy:
    image: binwiederhier/ntfy
    command: serve
    environment:
      NTFY_BASE_URL: http://your-machine:8080
      NTFY_CACHE_FILE: /var/lib/ntfy/cache.db
      NTFY_CACHE_DURATION: 720h   # a month, so a phone that was off catches up at once
    volumes: ["./ntfy:/var/lib/ntfy"]
    ports: ["8080:80"]
```

Both phones must be able to reach that address (the same Wi-Fi, or a private network such as
Tailscale on both). When the machine is off the phones keep working and catch up later.

## The order of a store

Nobody types a store's layout (`lib/core/store_order.dart`). Each ingredient gets a section from
its name, which the tag sheet can correct. While a phone is "in" a store, every line ticked there
is recorded as coming after the line ticked before it (`pos/<store>/<ingredient>`, a number;
smaller is met sooner). A line that is already further along stays put; otherwise it moves to just
after the one before it, so where two trips disagree the latest wins. Sections are shown in the
order the walk has met them, the rest after in a usual supermarket order. A phone stops counting
as in the store two hours after its last tick, so ticks made at home teach nothing.

## Scanning a packet

The camera reads the barcode on the phone (`mobile_scanner`, with Google's ML Kit model inside
the app, so it works with no signal). The number is then looked up in two free lists
(`lib/data/products.dart`), and only the number is sent:

- [Open Food Facts](https://world.openfoodfacts.org), no key. Names are good; sizes are sometimes
  a serving rather than the packet.
- The USDA's [FoodData Central](https://fdc.nal.usda.gov) branded foods, which US makers file
  themselves, so brand and packet size are reliable. Without a key the app uses the public
  `DEMO_KEY`, good for ten lookups an hour; a free key from api.data.gov goes in Settings.

Where both answer, the name comes from the first and the brand and size from the second. A packet
neither knows is still remembered once you name it: the household keeps its own
`code/<barcode>` -> ingredient map, so the second scan of anything needs no network. A barcode a
store printed on something it weighed (meat, deli) starts with 2 and ends in the price; the price
part is dropped so the next pack of the same thing is recognized.

The scan button on the list keeps the camera open (`lib/ui/scan.dart`). Each barcode is dealt
with and the result shown under the picture with an Undo; the same packet counts again only after
four seconds out of view. "Type the number" takes the digits under the bars instead.

A packet that is not for any recipe becomes an extra: name it once ("Coffee") and choose whether
it goes on the list or is only remembered. From then on its barcode means that extra on both
phones. Scanned in a store, a listed extra is ticked; scanned at home when it is not on the list,
it is put on the list, which is how an empty carton gets itself bought again.

The lookups, the scanning session and the extras are checked against stand-ins in the tests; the
camera itself can only be tried on a phone.

## Reading a label

For what a barcode cannot say. A store prints its own barcode on what it weighs, which no public
list knows, and plenty of store brands are on neither list; the words are on the label all the
same. The phone turns a picture into lines of text (Google's ML Kit text reader, its model inside
the app; the picture is read on the phone and is not sent anywhere), and `lib/data/labels.dart`
turns the lines into a name and a size.

- **In the frame a barcode was seen in.** The scanner hands over the camera frame with each
  barcode. When neither list knows the barcode, that frame is read: a price sticker on a tray of
  meat gives "Ground Beef" and puts ground beef at the top of "Which ingredient is this?".
- **Is the pack enough?** A store-weighed pack says its weight on the sticker, so each time one
  is scanned for a line the app holds it against what the dinners need: "1.33 lb, and the dinners
  need 1.63 lb: 4 1/2 oz short." Its weight is not kept as the packet size, since the next pack
  will weigh something else.
- **A photograph, when the frame has nothing.** The frame around a barcode is often the back of
  the packet. "Read the label instead" (and "Read the label" on the sheet for one ingredient)
  opens the phone's own camera for one picture of the front or of the shelf tag. The picture is
  kept in the app's cache only until it has been read.

What counts as the name: the lines that are not dates, prices, weights, handling notes or
anything after "Ingredients:", and of those the one naming the ingredient in the most words, else
the tallest. What counts as the size: a number with a unit that is not a price or a nutrition
figure, the one beside "NET WT" first. The usual camera slips are allowed for ("0Z", "Ib").

The reading of text into a name and a size, and what the screens do with it, are checked in
`test/label_test.dart` with the text of made-up labels. What the phone's reader makes of a real
label can only be seen on a phone.

## Amounts in what the store sells

A recipe says "1 1/2 cups" of cheese and the bag says "8 oz" (`lib/core/amounts.dart`).

- **Cups and spoons become ounces** for what is sold by weight: cheese, flour, rice, sour cream,
  panko. The app knows roughly what a cup of each weighs (4 oz of shredded cheese, 6 1/2 oz of
  rice), from the ingredient's name. What the recipes said stays under the line. A spoonful of a
  spice stays a spoonful (any jar will do), and so does what comes in a bottle.
- **With the packet size it is a number of packets**: "2 × 8 oz", whether the recipes asked in
  ounces, cups or both. Things counted whole meet a bag sold by weight the same way, through what
  one of them weighs: three onions are one 3 lb bag.
- **Weights read the way the label does**: "1.25 lb" in the sections priced by the pound (meat,
  produce, deli), whole ounces elsewhere ("13.76 oz" of tomatoes is "14 oz").

Nothing is guessed about how many are in a pack sold by weight (tortillas, buns): those lines
stay as the recipes wrote them.

## Pictures on the list

A line for something fresh, a pasta, a cut of chicken or a cheese shows a small picture of it, and a tap on the picture opens the whole
thing: the difference between parsley and cilantro is in the leaves, and a name does not show it.
The pictures ship inside the app (`assets/produce/`), so they are there in a store with no signal.

Each starts as a sheet: one image with a transparent background and a row of things.
`tool/cut_produce.py` cuts it into its things:

```
python tool/cut_produce.py herbs.png parsley+,cilantro+,thyme+,chives+
python tool/cut_produce.py onions.png scallions,shallot,red-onion,yellow-onion,garlic
```

The names are the ingredients' ids in the recipes, left to right. A `+` crops the small picture
to the most detailed part, which is right for leaves; anything known by its outline is left
whole. The script writes both sizes of each as WebP and rewrites `lib/data/pictures.dart`, the
list of what there is a picture of. An ingredient drawn with another's picture (an onion is a
yellow one) is named in `lib/data/produce.dart`. The sheets themselves are not kept here.

A sheet with clear space from top to bottom between its things is cut there. One without (a
zucchini lying at a slant over the end of a cucumber, two heads of leaves that touch) is told
apart by shape, and each picture then shows only its own thing; that needs scipy as well as
Pillow and numpy. Either way `--contact preview.png` writes a picture of the result to look at.

## How it looks

`lib/ui/theme.dart` is the one place that says how the app looks: the colors (warm paper,
terracotta, a herb green), the serif the titles are set in (DM Serif Display, carried in
`assets/fonts` with its Open Font License), and the corners of buttons, cards and sheets. A
screen asks the theme for all of these and names no color or font of its own, so a change of
look is a change to that file. `test/theme_test.dart` holds it to three promises: text keeps
its contrast against every background it sits on, in the light theme and the dark one; no file
under `lib/ui` but the theme names a color or a font; and a title is never asked for bold, which
the serif does not have.

Each section of the shopping list has a small picture beside its name and the number of lines
still to find there (`assets/sections/`, cut by `tool/cut_produce.py --sections`). A day on the
Week shows its dinner's photo.

## Build and test

The Flutter version is pinned in `.fvmrc`.

```bash
flutter pub get
flutter analyze
flutter test                      # sync rules, reminders, the screens
flutter build apk --release       # build/app/outputs/flutter-apk/app-release.apk
```

Screens as PNG files, for looking over a change without a phone:

```bash
SHOTS_DIR=/some/folder SHOTS_PHOTOS=1 flutter test test/shots_test.dart
```

The icons (launcher, and the white shape Android shows in the status bar) are generated from
`art/icon.png`; after changing the art run `python tool/make_icons.py` (Pillow and numpy), and
`--check` says whether the committed files are current.

## Installing and updating

Android only installs an update signed with the same key as the copy already on the phone. The
app has one key; the computer that set it up (below) signs its own builds with it, and so does
GitHub.

To ship a version: raise `version:` in `pubspec.yaml` and push to `main` from any computer. The
"Phone app" workflow tests it, builds and signs the APK and attaches it to a release named
`app-v<version>`.

To put it on the phones: turn on Wireless debugging on each phone (Developer options, same Wi-Fi
as the computer) and run `install-phones.bat` in the repository's root, on any computer with adb.
It downloads the newest release's APK into `build/releases/` and installs it over adb on every
phone it finds, keeping everything the app holds; `install-phones.bat --list` only says which
version each phone has. Installs over adb are the route Android's developer verification leaves
open, which a downloaded APK tapped on the phone will not have for an unregistered developer.
`--build` builds on the computer instead, which only matches the phones' key on the computer
that set it up.

One-time setup, on a computer where `gh` is signed in as the repository's owner:

    python apps/dinner_planner/tool/signing_setup.py

It makes the key in `private/keys/` (ignored by git; keep that folder, it is the only other copy),
gives it to the repository as the four `ANDROID_*` secrets, points that computer's own release
builds at the same key through `android/key.properties` (never committed), and starts the first
signed build. `--check` says what is set up. It refuses to run as anyone but the owner and never
changes or deletes a computer's debug key. On any other computer a release build still falls back
to the debug key: fine for trying something on an emulator, not for the phones.

Which key becomes the app's key is settled once:

- If that computer's release builds already use a key (`android/key.properties`), that one.
- With `--adopt-debug-key`, a copy of that computer's debug key. Every copy installed from that
  computer so far carries it, so those phones take the signed releases as plain updates.
- Otherwise a new key, and every phone that has the app moves to it once (below).

### Moving a phone to the signed app

A copy that was installed from a computer has that computer's key. Unless that key became the
app's key, the signed APK will not install over it (Android says so and changes nothing): the old
copy has to be removed first, and removing it clears what the app kept.
Everything shared comes back from the other phone, so move one phone at a time:

1. On the phone that stays, check Settings shows the household as shared and both phones in step.
2. On the phone being moved, remove the app, install the signed APK, then join with the other
   phone's code (Settings, "Scan the other phone's code"). The plan, shopping list, stores, scans
   and notes arrive within a minute.
3. Set again what only that phone knew: whose phone it is, the reminder times, a USDA key.
4. Then do the same with the other phone.

With only one phone using the app there is nowhere for the shared part to wait, so pair a second
phone before moving the first.

### Updating from the phone itself

`lib/data/updates.dart`. From 0.10.0 a phone needs the computer once more at most. Twice a day
(when opened, and from the hourly background task) the app asks GitHub for the repository's
releases, taking the repository from the recipe site's address. When there is a newer `app-v`
release than its own version, a card on Tonight and in Settings says so, and the background task
says so once in a notification. "Update" downloads the APK into the app's cache, checks its size
and the SHA-256 GitHub publishes for it, and hands it to Android's installer, which asks before
installing. The first time, Android asks the owner to let Dinner Planner install apps. Android
itself refuses a file that is not signed with the app's key.

A release appears about a quarter of an hour after the change it holds, and until then the newest
release is the one before. So the phone also reads which version the repository's `pubspec.yaml`
is on (one more request to GitHub). While that is ahead of the newest release, a version is being
built: the card says so ("wait a few minutes and it is one update, not two"), Settings says so on
a phone that has the newest release already, no notification is sent, and GitHub is asked again
every ten minutes. A build that has not turned up after forty minutes is taken to have failed and
is no longer waited for. The card also says when its version was built.

Each phone also tells the other which version it runs (`ver/<device>`), and the line at the foot
of Tonight says when the two differ: an older phone ignores the facts a newer one writes.

Android's developer verification is due to reach the United States some time in 2027; from then a
tapped APK from an unregistered developer is refused, and adb stays open. Google's free
"limited distribution" account (up to 20 devices) covers an app like this one: register package
`dev.dinnerplanner.dinner_planner` with it before then.

## Not built yet

- Choosing the store by where the phone is; reading a label live, without a photograph, for what
  has no barcode at all.
