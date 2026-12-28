<div align="center"><h1>✨ CursorGlow</h1><p><strong>Never lose sight of your cursor again.</strong><br>
Keep a steady ring around your pointer, light up every click, or give each character a look of their own.</p>





Installation · Quick Setup · Features · Commands · Report a bug
</div>Quick Setup
Type /cgsetup to try a look for 10 seconds, choose when the glow appears, and apply it to your current profile. Select Skip to keep your settings.
Start with	What you'll see
Minimal	A small, soft white dot with no trail
Raid Ready	A blue ring, a pointer outline, and ripples on click
High Visibility	A bright yellow ring and outline, with different ripples for each mouse button
Calm Motion	A fixed-size ring without spinning, pulsing, bouncing, or trails
Click the minimap icon or type /cursorglow to open the full spellbook. Search for a setting, use Try It to preview an effect, or browse all 43 presets.
PvP tip — Want a quiet screen in town and a clear pointer in a battleground? Open Setup & Profiles → Auto Switch and assign High Visibility to Battlegrounds & Arenas. Leave Open World on Don't change to return to your usual profile when you leave.

What's new in 8.8
- Quick Setup brings four starter looks, live previews, and visibility controls together on one page.
- Duplicate current makes a separate copy of your active profile so you can experiment and keep the original.
- Review changes shows the current and incoming values before you apply a shared look.
- Undo Import remembers up to five imports per profile until you reload the UI or log out.
- Expanded localization adds Brazilian Portuguese and translates more of the spellbook, profile controls, and sharing tools.
Type /cgnew to reopen the update notes in game.
Features
<details>
<summary><strong>🎨 Glow, color, and movement</strong></summary>Choose from 43 glow textures, including rings, stars, swirls, runes, and flames. Use your class color, pick a custom RGB color, or cycle between colors.

The glow can grow as you move faster and shrink as you slow down. Set minimum and maximum sizes, or choose a fixed size. Add a pulse, spin, bounce, or elastic follow effect.
</details><details>
<summary><strong>⚔️ Combat visibility and camera controls</strong></summary>Operation mode	Behavior
Enabled Always	The glow responds to movement in and out of combat. It can disappear when the mouse stops.
Enabled in Combat Only	The regular glow activates in combat. Shake to Find can still work outside combat if configured.
Always Show on Cursor	The glow stays visible even when the pointer is still.
Disabled	Turns off the regular cursor effects.
You can also hide the glow while turning the camera and adjust the fade time.

Checking combat-only mode? Close the spellbook first. Its live preview can show the glow outside combat while you're editing.
</details><details>
<summary><strong>🖱️ Custom pointers, outlines, and Shake to Find</strong></summary>
Choose a gauntlet or elemental pointer, match your class, or keep the game's pointer and add an outline. Contextual icons can change when you point at enemies, loot, NPCs, and gathering nodes. The available cues depend on what the game exposes.

Shake the mouse to briefly enlarge the glow. Adjust sensitivity, size, duration, and cooldown.

The optional custom pointer uses WoW's software cursor and can feel less responsive at low frame rates. If the pointer looks wrong, type /cgcursor fix to disable the replacement and restore your previous cursor setting.
</details><details>
<summary><strong>💫 Trails, clicks, and Wacky Magic</strong></summary>
Add up to five trails, tune their length and spacing, and give left and right clicks different ripple colors. Click bursts and idle sparkles have their own textures and colors.

For something more playful, try orbiting satellites, a wisp companion, ghost images, mirrors, lightning, comets, a black hole, or idle doodles.
</details><details>
<summary><strong>🌈 Accessibility and low-motion options</strong></summary>
Try Color Safe for a blue ring and orange outline, Big & Bold for a large fixed-size glow, or Calm Motion for a steady ring. Under Setup & Profiles → Accessibility, you can adjust color vision settings and the high-contrast threshold.
</details><details>
<summary><strong>🧙 Class themes, holidays, and celebrations</strong></summary>
Match your glow to your class or specialization, add holiday effects, or tint it when you point at friendly, neutral, or hostile units. Optional celebrations include achievement fireworks, level-up effects, loot sparkles, and ready-check pulses.
</details><details>
<summary><strong>📚 Saved looks, profiles, and Auto Switch</strong></summary>- My Looks saves a visual style you can reuse across characters.
- Profiles store a broader setup, including visibility and performance options.
- Global Profile shares one setup across characters. Turn it off to select a personal profile.
- Auto Switch selects a look or profile for the open world, dungeons, raids, battlegrounds and arenas, or delves and scenarios.
To make a backup, open Setup & Profiles → Profiles, enter a new profile name, and choose Duplicate current. The copy becomes your active profile.
</details><details>
<summary><strong>📤 Share, preview, and undo a look</strong></summary>
Open Setup & Profiles → Share Your Look.
1. To share your setup, choose Create share string and copy the CG1: code.
2. To try someone else's setup, paste their code and select Review changes.
3. Check the destination profile and scroll through the old and new values.
4. Choose Preview for a 10-second look at the glow and trails. Select Apply to confirm all listed changes, including any custom pointer settings.
5. Use Undo Import to step back through up to five imports on that profile.
Preview leaves the hardware cursor setting alone. Undo restores imported fields, including later edits to those fields. Reloading or logging out clears the history. Copying over or resetting a profile clears its history too.
</details><details>
<summary><strong>⚙️ Low CPU Mode and diagnostics</strong></summary>
Low CPU Mode reduces decorative updates, shortens trails, and limits particles while keeping custom pointer movement at full update speed. You can also set an FPS threshold and choose whether CursorGlow switches to Low CPU Mode or temporarily disables effects when frame rates stay low.

Open Setup & Profiles → Performance or type /cgperf on. Play normally, then type /cgperf to see update rates, particle counts, and whether the effects loop is asleep. These counters measure addon activity. Use an in-game profiler to measure CPU time or FPS changes.
</details><details>
<summary><strong>🎮 Ink Mode and Snake</strong></summary>
Draw on your screen to point something out during a stream or screen share. Enable Ink Mode under Games, then hold your chosen modifier or use /cgink.

Waiting in queue? Type /cgsnake to play Snake with your mouse. The game ends when you enter combat.
</details>Commands
Command	Action
/cursorglow	Open or close the spellbook
/cgsetup	Open Quick Setup
/cgnew	Show what's new
/cgcursor on · /cgcursor off	Enable or disable the custom pointer
/cgcursor status	Check the current cursor state
/cgcursor fix	Turn off the custom pointer and attempt to restore the original setting
/cgperf on · /cgperf	Start session counters or print a report
/cgperf reset · /cgperf off	Restart or stop the counters
/cgink · /cgink clear	Toggle the pen or erase the drawing
/cgsnake	Start or stop Snake outside combat
/cgdisco	Start or stop Dance Party when enabled
Installation
<details open>
<summary><strong>📦 Addon manager</strong></summary>Search for CursorGlow in the CurseForge App or Wago Addons. Select the correct WoW installation and check the version offered for your client.
</details><details>
<summary><strong>📁 Manual installation and updates</strong></summary>1. Exit WoW. If you're upgrading, back up your CursorGlow folder and SavedVariables.
2. Check GitHub Releases for a packaged build for your client. A fresh installation needs the complete package, including libraries and artwork. GitHub's automatic source archives may omit these files.
3. Extract the CursorGlow folder into your client's Interface/AddOns/ directory. On Retail, the resulting path should be World of Warcraft/_retail_/Interface/AddOns/CursorGlow/CursorGlow.toc.
4. Start WoW and enable CursorGlow in the AddOns list at character selection.
Using an update-only ZIP? Merge it into your existing CursorGlow folder and overwrite matching files. Keep your libraries, textures, pointer artwork, and SavedVariables.
</details>Compatibility
CursorGlow 8.8 targets the following clients. The interface numbers come from [CursorGlow.toc](CursorGlow.toc).
Client	Interface
World of Warcraft Retail	120105
WoW Forever	16001
Localization
CursorGlow follows your game language. British English uses the English strings. Some longer descriptions, effect names, and diagnostic messages still appear in English.
Language	Locale	Contributor
English	enUS	Built-in
Spanish (Spain)	esES	Built-in
Spanish (Latin America)	esMX	Built-in
French	frFR	Built-in
German	deDE	Built-in
Italian	itIT	Built-in
Portuguese (Brazil)	ptBR	Built-in
Korean	koKR	Built-in
Russian	ruRU	Built-in
Ukrainian	ukUA	Built-in
Chinese (Simplified)	zhCN	EKE00372
Chinese (Traditional)	zhTW	EKE00372
Special thanks to EKE00372 for the original Simplified and Traditional Chinese translations.
Contributing
Found a bug? Open an issue with your WoW client, CursorGlow version, game language, steps to reproduce, and the first Lua error if one appeared. Screenshots help with pointer alignment and text that doesn't fit.

Feature suggestions, translation improvements, and pull requests are welcome.
<div align="center"><strong>Created by Sharpedge_Gaming</strong>

<em>Because even a cursor deserves to shine.</em>
</div>
