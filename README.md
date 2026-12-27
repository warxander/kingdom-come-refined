# Kingdom Come: Refined

**Version 1.0.0** · **Kingdom Come: Deliverance II 1.5.6 (Steam)** · **Normal mode**

Kingdom Come: Refined (KCR) slows progression, moves perks into quest rewards and brings selected Hardcore combat and economy settings to Normal mode. It also adds equipment with trade-offs and shortcuts for routine tasks such as brewing potions and opening simple locks.

[Installation](#installation) · [Save compatibility](#save-compatibility) · [Uninstall](#uninstall) · [Full changelog](CHANGELOG.md) · [Build from source](#build-from-source)

## Requirements

- Kingdom Come: Deliverance II **1.5.6** for Windows on Steam.
- **Normal mode only.** Disable KCR before playing Hardcore. Both modes use shared game tables.
- Supports English and Russian languages.

## Installation

1. Close the game and back up your saves.
2. In Steam, right-click the game and select **Manage → Browse local files**.
3. Extract the release archive `KingdomComeRefined.zip` into the game's `Mods` folder. Create the folder if needed. The manifest should be at `Mods/kingdomcomerefined/mod.manifest`.
4. If you use `Mods/mod_order.txt`, add `kingdomcomerefined` on its own line.
5. Start the game in **Normal** mode.

Mods that replace the same quest graphs, interactions or gameplay tables may conflict with KCR.

## Save compatibility

**A new game is recommended.** Completed quests may no longer grant their new rewards. Previously spent perk points and loot already generated in the world may also differ from a new playthrough.

## Uninstall

1. Close the game.
2. Delete `Mods/kingdomcomerefined` and remove its line from `Mods/mod_order.txt` if present.
3. Load a save made before installation to restore the original progression and inventory.

## Gameplay changes

The [changelog](CHANGELOG.md) lists the original and revised values, including all quest rewards, potions and named items.

### Progression and exploration

- [**Numbskull**](https://kingdom-come-deliverance.fandom.com/wiki/Numbskull/KCD2) reduces all XP gains by **40%** from the start.
- Each tree starts awarding perk points at **level 8** instead of 6. Each tree offers two or three starting choices. The estimated point cap drops from 13 to **7–9** per tree. See [perk levels](CHANGELOG.md#perk-trees-and-levels).
- **30 perks** become permanent rewards for completing [23 quests and quest lines](CHANGELOG.md#permanent-quest-rewards).
- [**Liberal Arts**](https://kingdomcomedeliverance.wiki.gg/wiki/Perks_(KCD2)#:~:text=Liberal%20Arts) shows dialogue check difficulty from the start, previously Scholarship 10.
- [**Explorer**](https://kingdomcomedeliverance.wiki.gg/wiki/Perks_(KCD2)#:~:text=Explorer) moves from Scholarship 18 to **10**. Discovering a new point of interest grants **+10% to all XP for 24 in-game hours**. Further discoveries during the effect do not refresh it. The perk no longer reveals the map.
- **Mentorship** grants **+5% XP for 24 in-game hours** in the skills a trainer teaches. It costs 15 Groschen plus 3 times the rounded average of Strength, Agility, Vitality and Speech. Only one lesson can be active at a time.
- The Russian descriptions of [**Ranger Run**](https://kingdomcomedeliverance.wiki.gg/wiki/Perks_(KCD2)#:~:text=Ranger%20Run) and [**Heartseeker II**](https://kingdomcomedeliverance.wiki.gg/wiki/Perks_(KCD2)#:~:text=Heartseeker%20II) now clarify Stamina regeneration and total damage.

### Combat and equipment

Groups attack more aggressively. Normal uses the combat scaling from [**Punchable Face**](https://kingdom-come-deliverance.fandom.com/wiki/Punchable_Face) and Henry takes **10% more Health damage** from hits. The duel with Žižka at Nebakov uses his Hardcore stats. Perfect Block and stealth actions use the Hardcore time settings.

| Perk | Change |
| --- | --- |
| [**Shieldbreaker**](https://kingdom-come-deliverance.fandom.com/wiki/Shieldbreaker) and [**Keeping a Distance**](https://kingdom-come-deliverance.fandom.com/wiki/Polearms/KCD2#:~:text=Keeping%20a%20Distance) | Available from the start. |
| [**Arm of Beowulf**](https://kingdom-come-deliverance.fandom.com/wiki/Arm_of_Beowulf) | One-handed longsword damage penalty reduced from 20% to zero. Attack speed stays at −30% and Stamina cost at +20%. |
| [**Ambusher**](https://kingdom-come-deliverance.fandom.com/wiki/Stealth/KCD2#:~:text=Ambusher) | Damage against unaware targets increases from +20% to **+33%**. |
| [**Eagle Eye**](https://kingdom-come-deliverance.fandom.com/wiki/Marksmanship#:~:text=Eagle%20Eye) | Time runs at 50% speed instead of 20% when aiming a bow or crossbow, for 3 seconds or until you fire. |

**52 named items** include 16 rings, 16 amulets and 20 weapons. Each family has a Trosky and a Kuttenberg version with distinct strengths and drawbacks. Find them in stashes, on enemy leaders and in the rotating stock of specialist merchants.

### Defeat in combat (experimental)

A melee hit from an eligible bandit in a regular camp can knock Henry unconscious. The attacker takes **3–5% of his Groschen** and up to **three items** from different categories. Named items and quest equipment are protected.

Henry wakes up at a nearby settlement after **2–4 in-game hours** with **10% Health** and a report of his losses. This feature targets specific camp encounters and excludes duels, arrests, mounted combat and animal attacks.

### Trade and reputation

- Trade and paid repairs use selected Hardcore settings. Specialists pay up to **20% more** for goods in their trade. [Merchant categories and rates](CHANGELOG.md#specialist-merchants)
- Reputation changes spread over shorter distances and to fewer factions. Routine hits, collisions and greetings affect the individual NPC. Trade and dialogue mostly affect local relationships.
- Reputation gains increase by **25%**. Penalties for trespassing, sneaking, disorderly conduct and drawing a weapon are halved. Accidental collisions cost 75% less reputation. Selected serious offenses cost 25–100% more.
- Low reputation makes trade less favorable. At 50 reputation the buying factor rises from 1.25 to 1.325 and the selling factor falls from 0.25 to 0.175. Maximum reputation retains the original rates.
- [**Partner in Crime**](https://kingdomcomedeliverance.wiki.gg/wiki/Perks_(KCD2)#:~:text=Partner%20in%20Crime) now provides half its original bonus to selling stolen goods safely.

### Survival and movement

Food poisoning drains Health 20% faster. Bleeding uses the Hardcore resistance modifier. Healing potions restore Health 25% more slowly.

| Perk or effect | Change |
| --- | --- |
| [**Next to Godliness**](https://kingdomcomedeliverance.wiki.gg/wiki/Perks_(KCD2)#:~:text=Next%20to%20Godliness) | Washing no longer restores 10 Health. Going to bed clean still improves healing during sleep by 25%. |
| [**Revenant**](https://inara.cz/kingdom-come-2/perk/235/) | Ranks I / II restore Health up to 35 / 60 instead of 50 / 75. Recovery drops from 0.125 to 0.05 Health per second. |
| [**Flower Power**](https://kingdom-come-deliverance.fandom.com/wiki/Flower_Power/KCD2) | Carrying more than 30 unspoiled fresh or dried herbs grants +10% Speech XP instead of +2 Charisma. |
| [**Creeping Phantom I / II**](https://kingdomcomedeliverance.wiki.gg/wiki/Perks_(KCD2)#:~:text=Creeping%20Phantom) | Sneaking speed bonus drops from +15% / +35% to +10% / +20%. |
| [**Seven-League Boots I / II**](https://kingdomcomedeliverance.wiki.gg/wiki/Perks_(KCD2)#:~:text=Seven-League%20Boots) | Boots you repair yourself reduce sprint Stamina cost by 10% / 20% instead of 25% / 50%. |

### Alchemy and drinking

- Preparation potions and perfumes generally last longer and give smaller bonuses. Combat potions give short bursts of power and cause intoxication. Higher quality means less alcohol. Potions no longer provide positive Energy or Nourishment on use.
- **Henry's Fox** grants +5 Speech and +15% XP, down from +7 and +50%. **Saviour Schnapps** keeps its healing and save effects but loses its stat bonuses. **Henry's Bane Poison** deals 80 damage over 30 seconds instead of 110 over 15.
- [**Routine**](https://kingdomcomedeliverance.wiki.gg/wiki/Autobrew) (Alchemy 10, experimental) repeats a recipe you have brewed by hand. Brew it or select **Prepare**, exit the minigame and hold the interact button at the bench. The batch yields up to two potions plus [**Secret of Matter**](https://kingdomcomedeliverance.wiki.gg/wiki/Perks_(KCD2)#:~:text=Secret%20of%20Matter) bonuses where applicable, with a maximum quality of Strong and 10% of normal XP.
- [**Enthusiast**](https://kingdomcomedeliverance.wiki.gg/wiki/Perks_(KCD2)#:~:text=Enthusiast) merges into [**Creative Soul**](https://kingdomcomedeliverance.wiki.gg/wiki/Perks_(KCD2)#:~:text=Creative%20Soul) at Vitality 8. Brewing suspends hunger and restores Energy from a single source.
- [**Potion Seller**](https://kingdom-come-deliverance.fandom.com/wiki/Potion_Seller) raises the selling price of your own potions by 10% instead of 30%.

### Thievery

**Force Open** lets Henry break eligible locks instantly. Each attempt makes noise, can alert witnesses and costs the same Stamina whether it succeeds or fails. Success starts at 50% and rises to 90% with Strength. Harder locks still require other methods.

| Lock | Minimum Strength | Strength for 90% | Max Stamina spent |
| --- | ---: | ---: | ---: |
| Very Easy | 10 | 15 | 40% |
| Easy | 15 | 22 | 55% |
| Medium | 22 | 30 | 70% |

### Mutt and horses

- [**Hunt!**](https://kingdom-come-deliverance.fandom.com/wiki/Houndmaster/KCD2#:~:text=Hunt%21), [**Search!**](https://kingdom-come-deliverance.fandom.com/wiki/Houndmaster/KCD2#:~:text=Search%21) and [**Bark!**](https://kingdom-come-deliverance.fandom.com/wiki/Bark%21) unlock with [**Lifesaver**](https://kingdom-come-deliverance.fandom.com/wiki/Lifesaver) when Mutt joins you.
- [**Heightened Scent**](https://kingdom-come-deliverance.fandom.com/wiki/Heightened_Scent) adds a quiet warning bark when Mutt detects nearby threats outside combat. His fast travel warning remains.
- [**Body Heat**](https://kingdom-come-deliverance.fandom.com/wiki/Body_Heat) grants +20% Energy recovery when sleeping outdoors near an obedient Mutt, replacing the bed quality bonus.
- [**Defender**](https://kingdomcomedeliverance.wiki.gg/wiki/Perks_(KCD2)#:~:text=Defender) reduces the damage Mutt takes by 25% instead of 10%.
- Your horse carries 15% less by default. [**Saddler**](https://kingdom-come-deliverance.fandom.com/wiki/Saddler) replaces +1 Thievery while pickpocketing with +20% horse carrying capacity regardless of equipment.

## Build from source

Use Windows PowerShell, Python 3.9 or later and the installed Steam version of the game. The build uses the Python standard library.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\build.ps1
```

For a custom Steam library or Python executable, pass either or both paths.

```powershell
.\build.ps1 -GamePath 'D:\SteamLibrary\steamapps\common\KingdomComeDeliverance2' -PythonPath 'C:\Python313\python.exe'
```

The build checks the game version, validates the packaged data and writes `dist/KingdomComeRefined.zip`. It does not install the mod.

## License

Original code, text and documentation by KCR contributors are available under the [MIT License](LICENSE). Game files and assets belong to their respective owners.
