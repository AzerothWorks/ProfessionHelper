PROFESSIONHELPER 0.2.5 – WORLD OF WARCRAFT: FOREVER
Version 0.2.5 | 1 January 2027
Next rank: choose training guidance or continue to the current cap.
Switch back using the button next to your skill. The choice is saved per
character, profession and rank. Choosing training never spends money.
First Aid: craft available bandages first. Books remain on the full shopping list until needed.
Open a merchant for a quote for the active profession and full skill goal.
Buy available starts a queue. Close either window to cancel remaining buys.
Only coin offers are used. Packs are bought whole, without exceeding demand.
Bank stock uses the last snapshot if enabled. Visit the bank to refresh it.
If a purchase times out, check your bags before restarting.

The active profession and its current skill goal determine what to keep.
Check the red line in the simple guide. Show keep list prints the quantities
to retain from your bags. Opening a vendor also prints this reminder.
Item tooltips show the planned total to keep in bags after included bank stock.
These are warnings only. Manual and automatic sales remain possible.
Changing professions or goals changes the list. An unmarked item may still be
useful for another profession or a later goal.

Batches use ordinary free bag slots and known partial stacks. For unknown
outputs the estimate allows one craft per slot. Fine Leather Belt batches
are limited to five. Once Dark Leather Belt is available, the guide prefers
using ready parts first. Click again to begin each new batch.

Skip bank in the bottom right excludes bank stock for this character across professions. Include bank restores the saved inventory.

Enchanting. Manual enchants show the estimated attempts left and how many you can do now. When bags run out, use the main action for a step-only refill. The full shopping list still covers the entire goal.
27 December 2026

At login ProfessionHelper pauses if ForeverProfessionMaster is loaded.
To use ProfessionHelper, disable ForeverProfessionMaster in AddOns and /reload.
No other addon settings are changed. Type /ph to repeat the warning.

INSTALL / UPDATE
1. Log out of the game.
2. Extract ProfessionHelper into Interface/AddOns so that
   Interface/AddOns/ProfessionHelper/ProfessionHelper.toc exists.
3. Overwrite the previous addon files. Keep the WTF folder and SavedVariables.
4. Disable the old BlacksmithHelper and EngineeringHelper if installed.
5. Log in and open with /ph or the minimap button. Visit your bank once.

WHAT'S NEW
- Report bug / Fehler melden button (also /ph bug).
- English and German interface selected automatically using GetLocale().
  Other client locales use English UI text. Game names (profession, item,
  recipe, map) are obtained from the game when available. Uncached or unknown
  names use the English catalog fallback. Some NPC names in guide notes are
  canonical English names, especially when no localized name API is available.
- Removed the Advanced button and its player-facing navigation.
  Blacksmithing and Engineering retain dedicated Route options.
- Recipe validation preserves canonical IDs and English saved keys across locales.
- Both Horde and Alliance: trainer, vendor, auction house and quest navigation
  uses the nonlocalized faction token; gathering starts in faction-specific areas.
- Existing bank cache, goals, route settings and craft history are preserved.

PROFESSIONS (skill 1–300)
Blacksmithing, Engineering, Alchemy, Enchanting, Leatherworking, Tailoring,
Mining, Herbalism, Skinning, Cooking, Fishing, First Aid.

HOW TO USE
Choose profession and skill goal. Follow the Next Action card:
train, collect materials, buy recipes or missing items, gather, smelt or craft.
AH purchases require confirmation. Check the shopping list before buying.
Bank snapshots are updated when opening the bank. Items must be in bags to craft.
The game's batch crafting API is used; batches are bounded by skill and materials.
Enchanting requires manual target selection. Gathering waypoints are areas.
First Aid, Cooking and Fishing have separate books and Artisan quests.
Waypoints use TomTom or the game map API when available. Unknown vendor
locations show hints rather than guessed coordinates.

BUG REPORTING
Click Report bug or run /ph bug. Describe the issue and expected result.
Paste a Lua error from BugSack/BugGrabber or the game's error window if available.
Generate report, review the text, press Ctrl+C, and paste into the maintainer's
issue tracker/support channel. The report includes addon/client version,
locale, faction, profession/skill, goal, step key, recipe ID and action state.
No character name, realm, chat, email address, account or full bag/bank
inventory is collected automatically. User-entered text may contain personal
information: always review before sharing.

WoW addons cannot directly send web requests or emails. Public issue tracker: https://github.com/AzerothWorks/ProfessionHelper/issues

COMMANDS
/ph                 Open/close guide
/ph bug             Open bug reporter
/ph professions     Select profession
/ph <English name>  Change profession (also available in localized names)
/ph way trainer|gather|quest|ah|bank|mail|forge|anvil
/ph trainer         Trainer diagnostics
/ph debug           Additional chat diagnostics

TEST STATUS
Version 0.2.1: all Lua files syntax-checked with texluac.
The following simulated test results are inherited from version 0.2.0.
Automated simulated client tests: 12 professions x 299 starting skill values
x 2 factions x 3 locales (enUS, deDE, frFR fallback) = 21,528 planner cases.
Checked faction-appropriate trainer/waypoint returns, gathering starts,
localized recipe name and ID validation, opening the wizard/route/bug panels,
and report text under the same simulated clients.
No live WoW Forever client test performed. NPC coordinates, recipe data,
trainer services, UI layout and actual crafting/AH transactions need in-game
verification. Check the first recipe and purchase before large purchases.

GERMAN / DEUTSCH
Installation: Spiel beenden, Ordner ProfessionHelper in Interface/AddOns
entpacken, alte Dateien überschreiben, WTF/SavedVariables behalten.
Mit /ph oder dem Minikartenbutton öffnen. Bank einmal besuchen.
Die Sprache folgt automatisch dem Spielclient (Deutsch/Englisch).
Andere Sprachen verwenden englische Oberflächentexte und lokalisierte
Spielnamen, soweit verfügbar.
Fehler melden: Button oder /ph bug, Fehler und erwartetes Ergebnis beschreiben,
optionale Lua-Fehlermeldung einfügen, Bericht erstellen und mit Strg+C kopieren.
Öffentlicher Fehlertracker: https://github.com/AzerothWorks/ProfessionHelper/issues Der Bericht
wird nicht automatisch gesendet. Vor dem Teilen persönliche Daten prüfen.
Unterstützt Horde und Allianz. Tests wurden simuliert, nicht im Live-Client.

DATA SOURCES RETAINED FROM 0.1.1
https://www.wow-professions.com/forever/
https://www.warcrafttavern.com/forever/guides/profession-trainers/
https://www.wowhead.com/forever
https://foreverbase.org/
https://outof.games/realms/forever/
Routes are estimates, not live optimized across recipes or Legacy perks.
Vendor prices are indicative; current availability and prices are game-side.
