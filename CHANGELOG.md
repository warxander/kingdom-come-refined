# Changelog — Kingdom Come: Refined

## 1.0.0 — Initial release

Kingdom Come: Deliverance II **1.5.6 (Steam)** · **Normal mode only** · English and Russian

Arrows show **original game → KCR**. Unchanged values are included for context. The quest and equipment sections contain spoilers.

[Combat](#combat) · [Progression](#progression) · [Quest rewards](#permanent-quest-rewards) · [Trade](#trade-and-reputation) · [Survival](#survival-and-rest) · [Defeat](#defeat-in-combat-experimental) · [Thievery](#thievery) · [Alchemy](#alchemy) · [Equipment](#named-equipment)

## Combat

### Combat settings

- Henry takes **10% more Health damage** from hits (`hlh × 1.10`).
- Group combat uses Hardcore settings. Enemies use the combat scaling from Punchable Face without its changes to hostility or surrender.

| Parameter | Original | KCR |
| --- | ---: | ---: |
| `CombatAutoAttackDelayIncreasePerAttacker` | 0.80 | 0.55 |
| `CombatMovePlayerSecondaryAttackerSpeedMultiplier` | 0.15 | 0.60 |
| `CombatMovePlayerSecondaryAttackerHuntMultiplier` | 0.10 | 0.16 |
| `CombatLevelMinToCombatRPGBonus` | 0.30 | 0 |
| `CombatLevelToRelativeAttackIncrease` | 0.50 | 0.42 |
| `CombatLevelToRelativeHealthLossDecrease` | 0.50 | 0.28 |

The following Hardcore time settings are applied explicitly. They match the defaults in version 1.5.6.

| Parameter | Multiplier |
| --- | ---: |
| `StealthTimeWarpSpeed` | 0.5 |
| `TimeWarpPBFadeSpeedForOpp` | 0.4 |
| `TimeWarpPBFadeSpeedForPlayer` | 1 |
| `TimewarpStealthPBSpeedForOpp` | 1 |
| `TimewarpSyncPBSpeedForOpp` | 0.4 |

### Duel with Žižka at Nebakov

The Normal duel uses the Hardcore modifiers for Žižka.

| Parameter | Original | KCR |
| --- | ---: | ---: |
| Vitality | ×0.4 | ×1.5 |
| Agility | ×0.8 | ×1.3 |
| Strength | ×0.7 | ×1.2 |
| Swords | ×0.7 | ×1.3 |
| Defense | ×0.7 | ×1.8 |
| Health damage taken (`hlh`) | =0.75 | =0.85 |
| Melee attack (`wat`) | =0.10 | =1.25 |

### Combat perks

| Perk | Change |
| --- | --- |
| Shieldbreaker | Heavy Weapons 6 → starting perk. Keeps `ewd ×0.85` and `dew ×2`. |
| Keeping a Distance | Polearms 6 → starting perk. Keeps the ×1.75 weapon defense multiplier. |
| Arm of Beowulf | One-handed longsword damage penalty −20% → 0%. Attack speed stays at −30% and Stamina cost at +20%. |
| Ambusher | Damage against unaware targets +20% → +33%. |
| Eagle Eye | Time scale while aiming a bow or crossbow ×0.20 → ×0.50. Lasts 3 seconds or until the shot. |
| One Shot at Glory | Next shot after a ranged kill +50% → +30% damage. Window 11 → 16 seconds. |

## Progression

- Numbskull applies from the start of Normal mode. All XP gains use a multiplier of **0.60** instead of 1.
- `MaxPerkPoints` drops from 13 to **9** per tree.
- `MinLeftoverPerks` increases from 0 to **2**, leaving more choices unspent.
- Liberal Arts moves from Scholarship 10 to the starting perks and shows dialogue check difficulty. Its visible effect and hidden ability use `GameplayHidden` and `SystemHidden` to survive Lethean Water.
- The small-tree exemption threshold stays at 5. `MinLevelForPerkPoints` rises from 6 to **8**. The game calculates the exact award schedule.
- Purchasable perks drop from 268 to **232**. Of the original perks, 30 become quest rewards, three become starting perks and three unlock with Mutt. Enthusiast merges into Creative Soul. Routine is new.
- The estimated total point cap drops from **260 to 175**. Each tree offers two or three choices at level 8 with no earlier rank required.

| Tree | Purchasable perks | Estimated point cap | Choices at level 8 |
| --- | ---: | ---: | ---: |
| Main Level | 17 → 16 | 13 → 9 | 3 |
| Strength | 13 → 11 | 13 → 9 | 2 |
| Agility | 13 → 12 | 13 → 9 | 3 |
| Vitality | 13 → 11 | 13 → 9 | 3 |
| Speech | 13 → 11 | 13 → 9 | 3 |
| Warfare | 13 → 12 | 13 → 9 | 3 |
| Swords | 13 → 12 | 13 → 9 | 3 |
| Heavy Weapons | 13 → 10 | 13 → 8 | 2 |
| Polearms | 13 → 11 | 13 → 9 | 2 |
| Marksmanship | 13 → 12 | 13 → 9 | 3 |
| Unarmed | 13 → 12 | 13 → 9 | 3 |
| Alchemy | 15 → 13 | 13 → 9 | 3 |
| Craftsmanship | 13 → 12 | 13 → 9 | 3 |
| Drinking | 13 → 12 | 13 → 9 | 3 |
| Horsemanship | 14 → 13 | 13 → 9 | 2 |
| Houndmaster | 13 → 9 | 13 → 7 | 2 |
| Scholarship | 13 → 9 | 13 → 7 | 2 |
| Survival | 13 → 11 | 13 → 9 | 3 |
| Stealth | 14 → 12 | 13 → 9 | 3 |
| Thievery | 13 → 11 | 13 → 9 | 3 |

### Perk trees and levels

- Pack Mule moves from Strength 8 to Main Level 8. It still adds 12 carrying capacity.
- Well-Built moves from Main Level 16 to Strength 16. It still adds 2 carrying capacity per Strength level, including earlier levels.
- Enthusiast (Alchemy 6) merges into Creative Soul (Vitality 8). Brewing suspends hunger and restores Energy from one source. Sharpening, blacksmithing and dice still restore Energy.
- Routine unlocks at Alchemy 10 and has one rank. The table lists the other level changes for purchasable perks.

| Tree | Original level → KCR level |
| --- | --- |
| Main Level | 6 → 8 (Charming Man, Opportunist) · 8 → 10 (Memorable) · 8 → 12 (Driven by Vengeance) · 8 → 14 (Undaunted Cavalier) · 10 → 18 (Local Hero) · 12 → 16 (Night Crawler) · 14 → 18 (Blood of Siegfried) |
| Strength | 6 → 8 (Train Hard, Fight Easy!) |
| Agility | 6 → 8 (Deft Hands) |
| Vitality | 6 → 8 (Ascetic) |
| Speech | 6 → 8 (Polished Wares) · 12 → 16 (Ladies' Man) |
| Warfare | 6 → 8 (Head Protection, Steadfast) · 8 → 14 (Against All Odds) · 16 → 18 (One Man Army) |
| Swords | 6 → 8 (Opening Strike, Precise Strike) · 8 → 10 (Tendon Slicer) |
| Heavy Weapons | 6 → 8 (Sundering Blow) |
| Polearms | 6 → 8 (Hardwood) |
| Marksmanship | 6 → 8 (Crippling Shot, Steady Aim) · 8 → 10 (Salvo) |
| Unarmed | 6 → 8 (Belligerent Brawler, The Harder They Fall) |
| Alchemy | 6 → 8 (Potion Seller) |
| Craftsmanship | 6 → 8 (Razor-Sharp, Seven-League Boots, Well-Fitted) · 8 → 10 (Helping Hand, Thorough Maintenance) |
| Drinking | 6 → 8 (Saint Vivian's Grace) |
| Horsemanship | 6 → 8 (Knight Training) · 8 → 12 (Towering Menace) |
| Houndmaster | 10 → 8 (Hellhound) |
| Scholarship | 6 → 8 (Cushion) · 10 → 8 (Contemplative) · 18 → 10 (Explorer) |
| Survival | 6 → 8 (On the Poacher's Trail, Wanderer) |
| Stealth | 6 → 8 (Bushman, One Way or Another) · 8 → 10 (Fleeting Shadow) |
| Thievery | 6 → 8 (Silent Fiddler) |

[Detailed progression notes in Russian](docs/quest-perks.md)

### Other perk changes

| Perk | Original | KCR |
| --- | --- | --- |
| Train Hard, Fight Easy! I / II and Deft Hands I / II | Long explanations of combat attributes | Short EN and RU descriptions of the one- and two-point reductions to Strength or Agility requirements. Effects unchanged. |
| Vanguard | −30% Stamina cost for shield blocks | −20% |
| Creeping Phantom I / II | +15% / +35% sneaking speed | +10% / +20% listed totals. Each rank adds `rms*1.10`. |
| Hermes' Haste | +20% sprint speed (`Sprint+1`) | Target +15% (`Sprint+0.75`). |
| Battle Cry I / II | +10% / +15% in descriptions, ×1.07 / ×1.12 in the table | +5% / +10% for 20 seconds (×1.05 / ×1.10). |
| Razor-Sharp | +10% Slash at 98% condition | +5%. The effect still ends at 75%. |
| Seven-League Boots I / II | −25% / −50% sprint Stamina cost | −10% / −20% with boots you repaired yourself. |
| Drunk's Luck, Heavy Duty, Tavern Brawler | Up to +4 Thievery, Craftsmanship and Unarmed respectively | Up to +3 during the positive phase of drunkenness. |
| Defender | Mutt takes 10% less damage | 25% less damage (`dmh*0.75`). |
| Leshy I / II | +15% / +25% forest Stamina regeneration and +2 / +4 Stealth | +5% / +10% regeneration and +2 / +3 Stealth. Each rank adds `srg*1.05`. Other bonuses and Wild Man are unchanged. |
| Partner in Crime | Stolen sale modifier `sks+1.0` | `sks+0.5`. Final detection risk depends on the sale. |
| Next to Godliness | +10 Health from washing and +25% healing during sleep if clean | Only +25% healing when going to bed clean. |
| Explorer | Scholarship 18, reveals the map | Scholarship 10, +10% to all XP for 24 in-game hours after discovering a point of interest. No stacking or refresh while active. |
| Flower Power | +2 Charisma with more than 30 unspoiled fresh or dried herbs | +10% Speech XP under the same conditions. |
| Balanced Diet | 72 hours, +20% Stamina regeneration and +10% Vitality XP | 24 hours, +10% regeneration and +10% Vitality XP. |
| Contemplative | −75% Nourishment and Energy consumption while idle | −25% Nourishment and −50% Energy consumption while idle. |
| Revenant | 0.125 Health/s up to 50 | 0.05 Health/s up to 35 |
| Revenant II | 0.125 Health/s up to 75 | 0.05 Health/s up to 60 |
| Enhanced Mixture | Up to 20 Health per potion during positive drunkenness | Up to 10 Health |
| Ranger Run | Activates after 10 seconds of fast sprinting | 6 seconds |
| Potion Seller | +30% selling price for homemade potions | +10% |
| Hunt! | Houndmaster 6 | Unlocks with Lifesaver when Mutt joins. |
| Search! | Houndmaster 6 | Unlocks with Lifesaver. |
| Bark! | Houndmaster 12 | Unlocks with Lifesaver. |
| Heightened Scent | Detects danger during fast travel | Also warns outside combat. Every 1.5 seconds, if within 12 m of Henry, Mutt checks for threats within 22 m and barks once per continuous threat. |
| Body Heat | +20% bed quality outdoors, capped at 50% | +20% Energy recovery sleeping outdoors near an obedient Mutt. Reward for Lackey. |
| Saddler | +20% Cobbler's kit efficiency and +1 Thievery when pickpocketing | Keeps the kit bonus and replaces Thievery with +20% horse carrying capacity with any tack. Reward for Lackey. |

The player's horse has 15% less base carrying capacity. With Saddler the two modifiers give 0.85 × 1.20 = 1.02 of the original capacity, all else being equal.

### Description fixes

| Perk | Original | KCR |
| --- | --- | --- |
| Blunt Force Trauma | Both languages showed +10% for `acm+0.075` | Both now show +7.5%. Damage is unchanged. |
| Ranger Run, Heartseeker II | Ambiguous Russian descriptions | Clarified Stamina regeneration and the total +25% damage bonus. |

### Permanent quest rewards

**30 perks from 20 trees** become rewards for completing 23 quests and quest lines. They cost no points, have no level requirement and use `GameplayHidden` to survive Lethean Water. The levels below are the original unlock requirements.

| Quest | Perks (former level) | Reward |
| --- | --- | --- |
| Battle of the Frogs and Mice | Burgher (10) | +1 Strength, Agility, Vitality and Speech in settlements. |
| Miri Fajta | Silver Tongue (6) | +4 Speech when haggling. |
| Troubadours | Final Offer (16) | One extra chance to save a deal. |
| Bad Blood | Water of Life (12), Wonders of Nature (8) | +25% potion healing speed and +20% Survival and Alchemy XP. |
| The Hermit | Hardened Steel (10) | Weapons Henry forges wear down 20% more slowly. |
| Opus Magnum | Wonders of Man (8), Nimble Fingers (6) | +20% Craftsmanship and Thievery XP. Build pickpocketing time 10% faster. |
| Lackey | Saddler (6), Body Heat (8) | +20% Cobbler's kit efficiency and horse carrying capacity. +20% Energy recovery when sleeping outdoors near Mutt. |
| Bird of Prey | Bounty of the Wild (10), Wonders of Beasts (8) | Extra hides, trophies and animal parts. +20% Houndmaster and Horsemanship XP. |
| The Best for Last | No Pain No Gain (8) | +15% Strength, Agility and Vitality XP in fistfights. |
| Invaders | Nightcap (6) | Sleep without a hangover. +10% bed comfort while drunk. |
| The Finger of God | Militia Training (8), Thunderous Blast (12) | Polearm Strength and Agility requirements −3. The first firearm shot reduces enemy Warfare and Defense by 3 and multiplies Courage by 0.75 for 20 seconds. The activation effect lasts 60 seconds. |
| Master Schindel's Toys | Featherweight (6) | −30% fall damage. |
| A Good Scrub | Hard-Working Lad (6) | Sacks and bodies weigh half as much. +8 lb carrying capacity and no extra Stamina cost while carrying them. |
| Ill Repute | Well-Dressed (10) | Body and clothing get dirty 20% more slowly. Washing in a trough removes all dirt from the body. |
| Primum Nil Nocere | Thick-Blooded (6) | Bleeding resistance `ibi ×2` for successfully treating Peter. |
| The Thunderstone | Art of Preservation (6) | Raw food and herbs spoil 50% more slowly. |
| Feast for the Poor | Master Cook (8) | Processing unspoiled food restores it to 100% condition. |
| The Thieves' Code | Ordinary Man (10) | Search probability and crime memory duration both use ×0.8. |
| The Spark | Quickhand (14), Thief's Eyes (10) | Lockpicking and pickpocketing detection radii ×0.3. Easier sale of stolen goods and a white marker for items safe to sell. |
| Ars Dimicatoria | Magister Dimicator (14) | +5 Swords for 30 seconds after a successful combo. |
| Lost Honour | Knight in Shining Armour (14) | +1 to +4 Charisma in plate armor (base modifier ×1.25). |
| Spoils of War | Strong as a Bull (12) | +20 lb carrying capacity. |
| Skeleton in the Closet | Brute Force (8), Brute Force II (18) | +5% Heavy Weapons damage per rank. |

[Quest triggers and progression notes in Russian](docs/quest-perks.md)

### Mentorship

- Mentorship grants **+5% XP** in the skills the trainer teaches.
- Duration is 24 in-game hours (86,400 seconds of world time).
- Price in Groschen is 15 + 3 × the rounded average of Strength, Agility, Vitality and Speech.
- Only one lesson can be active. You can buy another after it expires. Completing regular training also registers the trainer as familiar.
- The system covers 78 trainer records, 52 skill combinations and 27 training dialogue templates.

## Trade and reputation

- Normal inherits the Hardcore trade modifiers `bma −0.15` and `sma +0.15`.
- Paid repair cost modifier `RepairPriceModif` rises from 0.45 to 0.60.
- Normal reputation gains increase by 25% (×1.25).
- Penalties for 12 minor offense reactions are halved.

### Reputation spread

| Parameter | Original | KCR |
| --- | ---: | ---: |
| Propagation cap `ReputationPropagationCoefCap` | 0.15 | 0.05 |
| Spatial spread `ReputationSpatialPrapagation` | 0.25 | 0.10 |
| Spread distance `ReputationSpatialPropagationDistance` | 400 | 200 |
| Accidental collision `auto_hit_collision` | −0.08 | −0.02 |

147 reputation events use narrower targets from `reputation_change_target`.

| Event | Original targets | KCR targets |
| --- | --- | --- |
| Automatic hit and collision reactions (8) | 15 — all | 1 — NPC only |
| Direct reactions to death, melee hits and greetings (7) | 15 — all | 1 — NPC only |
| Individual crime reactions, witnesses, failed pickpocketing and hits on bandits (62) | 15 — all | 7 — NPC, faction and parent faction |
| Transactions, tips, haggling, dialogue checks and fleeing a confrontation (19) | 15 — all | 7 — NPC, faction and parent faction |
| Crime reports and automatic faction reactions (51) | 14 or 15 | 6 — faction and parent faction |

Reputation can still spread through parent factions. Crime classification and self-defense rules remain unchanged.

Memorable moves from Main Level 8 to 10. Spread multipliers `rpd`, `rpr` and `rpa` change from ×1.25 to ×0.80. Reputation gains receive `grm ×1.10`.

### Minor offenses

| Offense and reaction | Original | KCR |
| --- | ---: | ---: |
| Trespassing, individual | −0.03 | −0.015 |
| Trespassing, report | −0.05 | −0.025 |
| Sneaking, individual | −0.02 | −0.010 |
| Sneaking, report | −0.02 | −0.010 |
| Disorderly conduct, witness | −0.01 | −0.005 |
| Drawing a weapon, witness | −0.05 | −0.025 |
| Sneaking, witness | −0.02 | −0.010 |
| Trespassing, witness | −0.05 | −0.025 |
| Disorderly conduct, faction | −0.05 | −0.025 |
| Drawing a weapon, faction | −0.05 | −0.025 |
| Sneaking, faction | −0.10 | −0.05 |
| Trespassing, faction | −0.10 | −0.05 |

### Serious crimes

These are raw `change` values before the game applies other reputation modifiers. A dash indicates no separate change in that column.

| Crime | Individual / report | Witness / faction |
| --- | --- | --- |
| Theft | −0.25 / −0.15 → −0.35 / −0.21 | −0.10 / −0.10 → −0.14 / −0.14 |
| Lockpicking | −0.30 / −0.30 → −0.375 / −0.375 | −0.10 / −0.10 → −0.125 / −0.125 |
| Assault | −0.30 / −0.30 → −0.40 / −0.40 | −0.25 / −0.15 → −0.35 / −0.20 |
| Assault with Mutt | — | −0.25 / −0.15 → −0.35 / −0.20 |
| Murder | −0.60 / −1.50 → −0.90 / −1.50 | −0.45 / −0.30 → −0.675 / −0.45 |
| Murder with Mutt | — | −0.30 / −0.15 → −0.45 / −0.225 |
| Pickpocketing | Failed attempt −0.20 → −0.25 | −0.25 / −0.15 → −0.35 / −0.20 |
| Poisoning a pot | — | −0.20 / −0.10 → −0.30 / −0.15 |
| Desecrating a corpse | — | −0.30 / −0.15 → −0.45 / −0.225 |
| Horse theft | — | −0.10 / −0.05 → −0.20 / −0.10 |
| Grave robbing | — | −0.10 / −0.05 → −0.20 / −0.10 |

### Reputation and prices

| Parameter | Original | KCR |
| --- | ---: | ---: |
| `BarterPriceSellRepCoef` | 1.50 | 1.65 |
| `BarterPriceSellRepMultip` | −0.50 | −0.65 |
| `BarterPriceSellRepBuying` | 1.50 | 1.50 |

Estimated reputation factors before item condition, merchant filters, perks and other price modifiers.

| Merchant reputation | Buying from merchant | Selling to merchant |
| ---: | ---: | ---: |
| 0 | 1.50 → 1.65 | 0.10 → 0.10 |
| 25 | 1.375 → 1.4875 | 0.125 → 0.10 |
| 50 | 1.25 → 1.325 | 0.25 → 0.175 |
| 75 | 1.125 → 1.1625 | 0.375 → 0.3375 |
| 100 | 1.00 → 1.00 | 0.50 → 0.50 |

### Specialist merchants

The following base multipliers apply when merchants buy goods from Henry.

| Goods | General rate | Specialist rate | Specialists |
| --- | ---: | ---: | --- |
| Melee weapons | 0.40 | 0.48 | Blacksmiths, weaponsmiths, swordsmiths |
| Ranged weapons and ammunition | 0.40 | 0.48 | Bowyers, weaponsmiths, hunters, marksman trainers |
| Metal armor and helmets | 0.40 | 0.48 | Blacksmiths, armorers, metalworkers |
| Horse tack | 0.40 | 0.48 | Saddlers, horse traders, blacksmiths |
| Footwear | 0.40 | 0.48 | Cobblers |
| Clothing | 0.40 | 0.48 | Tailors |
| Potions and poisons | 0.40 | 0.48 | Apothecaries and herbalists |
| Game, meat, hides and trophies | 0.40 | 0.48 | Hunters, butchers, tanners |
| Herbs | 1.6667 | 2.00 | Apothecaries and herbalists |

The specialist rate is 20% higher than the general rate. Merchants selling herbs have a minimum price factor of 2.50. KCR adjusts 158 shop profiles. The final patch contains 171 shop records including named jewelry. Original rates varied by shop (e.g. 0.35, 0.40 and 0.50), so the difference from the original game varies.

## Survival and rest

- Bleeding resistance uses the Hardcore modifier `ibi ×0.75`.
- Healing potion recovery speed is ×0.75 (−25%). The Hardcore modifier is ×0.50.
- Food poisoning drains Health 20% faster. Minimum rate 0.10 → 0.12, maximum 0.50 → 0.60.

### Well Rested

The original effect gave +20% maximum Stamina for 5,760 seconds (`BasicTimed`). KCR grants **+10% Stamina regeneration for 24 in-game hours** (86,400 seconds, `WorldTimeTimed`).

| Bed quality | Minimum sleep |
| --- | ---: |
| High | 6 in-game hours |
| Exceptional | 4 in-game hours |

The DLC forge bed now uses Well Rested in place of its separate +20% maximum Stamina bonus.

## Defeat in combat (experimental)

- A melee hit that brings Henry to 1 Health or less can knock him unconscious. The system checks for threats within 35 m and accepts 79 designated camp bandits (20 in Trosky and 59 in Kuttenberg).
- Henry loses 3–5% of his Groschen, rounded down to the smallest currency unit.
- The attacker takes 1–3 eligible items, at most one per category. The lists include 65 weapons, 1,572 pieces of armor and 114 supplies. Quest gear and named items are protected. If fewer items qualify, only those available can be taken.
- Money and items go to the last eligible attacker. Henry gets a report of actual losses when he wakes.
- After 2–4 in-game hours Henry wakes with 10% Health.
- The destination is the closest of 23 eligible settlement fast travel points (7 in Trosky and 16 in Kuttenberg).
- The checks aim to exclude story fights, duels, arrests, mounted combat, animals and other encounters. Temporary protection lasts 2 seconds during an eligible fight and 10 seconds after confirmed defeat. If Henry does not fall unconscious, protection clears after 3 seconds.

Quest interactions and recovery still need in-game testing.

## Thievery

### Force Open

**Force Open** appears on eligible locked doors and containers when the normal lockpicking interaction is enabled and the primary action is free. The attempt spends Stamina immediately and plays an impact or lock-breaking sound. On success, open the object normally.

| Difficulty | Lock value | Minimum Strength | Strength for 90% | Maximum Stamina spent |
| --- | --- | ---: | ---: | ---: |
| Very Easy | 0 to <0.20 | 10 | 15 | 40% |
| Easy | 0.20 to <0.40 | 15 | 22 | 55% |
| Medium | 0.40 to <0.60 | 22 | 30 | 70% |
| Hard / Very Hard | 0.60 or higher | — | — | — |

- Success starts at 50% at the minimum Strength and increases linearly to 90%. Henry must have the full cost available. Success and failure cost the same.
- The action uses a door sound at ×5 noise. NPCs respond to the actual lock using the game's ownership, legality and visibility checks. The noise record lasts up to 3 seconds.
- The action is unavailable in combat or tense situations. Tutorial chests, locks with a special key and dynamic unlocking disabled, and chests that open automatically after unlocking are excluded.
- Success changes the native lock state and triggers the unlock notification. KCR grants no additional XP and consumes no items.

## Alchemy

Columns follow the four quality tiers. Times use the game's `duration` field and original timer type. World time is listed separately where relevant.

### Routine (experimental)

One new perk at Alchemy 10 covers 27 regular recipes. Brew a potion by hand or select a mastered recipe with **Prepare**, leave the minigame and hold Use at the bench.

- The batch matches the best manually brewed quality up to Strong. Henry's quality still requires manual brewing.
- Base yield is up to two doses plus Secret of Matter I (+1) and II (+2). Recipes limited to one dose keep that limit.
- Each batch uses the recipe's normal quantities of fresh or dried ingredients.
- XP is 10% of the base recipe reward with quality factors of 1, 1.35 and 2. Normal XP modifiers still apply.
- Recipe mastery uses `SystemHidden` and survives Lethean Water. Routine itself costs a regular perk point.
- The quest Fever Tonic, ammunition and soap still require manual crafting.

### Attributes and combat potions

| Effect | Weak | Regular | Strong | Henry's |
| --- | --- | --- | --- | --- |
| **Fox** — Speech | +3 → +1 | +3 → +2 | +5 → +3 | +7 → +5 |
| Fox — all XP | 0 → +3% | 0 → +6% | 0 → +9% | +50% → +15% |
| Fox — table duration | 48 min | 96 min | 96 min | 192 min |
| **Artemisia** — Strength | +2 → +3 | +4 → +3 | +4 → +3 | +6 → +3 |
| Artemisia — attack and defense Stamina cost | 0 | 0 → −10% | −15% | −35% → −25% |
| Artemisia — duration | 10 → 1 min | 10 min → 90 s | 10 → 2 min | 15 → 3 min |
| **Bowman's Brew** — Marksmanship | +3 | +3 | +5 → +3 | +8 → +3 |
| Bowman's Brew — aiming Stamina drain | 0 | −20% → −10% | −50% → −20% | −100% → −30% |
| Bowman's Brew — duration | 10 → 2 min | 10 → 3 min | 10 → 4 min | 15 → 5 min |
| **Embrocation** — Agility | +2 → +3 | +4 → +3 | +4 → +3 | +6 → +3 |
| Embrocation — sprint Stamina cost | 0 | −10% | −20% → −15% | −30% → −25% |
| Embrocation — duration | 10 min → 90 s | 10 → 2 min | 15 min → 150 s | 20 → 3 min |
| **Buck's Blood** — Max Stamina | +15% → +10% | +30% → +15% | +30% → +20% | +60% → +30% |
| Buck's Blood — Stamina regeneration | 0 | 0 | +15% → +10% | +30% → +15% |
| Buck's Blood — duration | 20 → 1 min | 20 min → 90 s | 40 → 2 min | 60 → 3 min |
| **Aqua Vitalis** — Health and Stamina lost to hits | −15% → −10% | −15% | −30% → −20% | −60% → −30% |
| Aqua Vitalis — bleeding resistance `ibi` | ×1 | ×1.15 → ×1.10 | ×1.30 → ×1.15 | ×1.60 → ×1.20 |
| Aqua Vitalis — additive fall damage modifier `fdm` | −0.15 → −0.05 | −0.15 → −0.10 | −0.30 → −0.15 | −0.60 → −0.20 |
| Aqua Vitalis — duration | 5 → 1 min | 10 min → 90 s | 10 → 2 min | 15 → 3 min |
| **Painkiller Brew** — reduction in max Stamina lost to low Health | 15% | 30% → 25% | 50% → 35% | 75% → 50% |
| Painkiller Brew — duration | 10 → 1 min | 15 min → 90 s | 20 → 2 min | 30 → 3 min |
| **Quickfinger Potion** — Thievery and Craftsmanship | +2 → +1 | +4 → +2 | +6 → +3 | +8 → +5 |
| Quickfinger — duration | 20 → 30 min | 20 → 40 min | 40 → 50 min | 60 min |
| **Aesop** — Horsemanship and Houndmaster | +3 → +1 | +3 → +2 | +5 → +3 | +7 → +5 |
| Aesop — detection by animals `ors` | ×0.80 → ×0.95 | ×0.50 → ×0.90 | =−1 → ×0.85 | =−1 → ×0.80 |
| Aesop — duration | 24 → 30 min | 48 → 45 min | 48 → 50 min | 96 → 60 min |
| **Anti-inflammatory Potion** — Agility and Strength | +1 | +2 | +2 | +3 |
| Anti-inflammatory Potion — Agility and Strength XP | 0 | 0 | +10% → +5% | +25% → +15% |
| Anti-inflammatory Potion — duration | 10 → 30 min | 10 → 40 min | 20 → 50 min | 30 → 60 min |
| **St. Roch's Potion** — Vitality | +1 → +3 | +1 → +3 | +2 → +3 | +3 |
| St. Roch's Potion — potion healing speed | +15% → +10% | +30% → +20% | +30% | +50% → +40% |
| St. Roch's Potion — Vitality XP | 0 | 0 | +10% → +8% | +25% → +15% |
| St. Roch's Potion — duration | 20 → 1 min | 20 min → 90 s | 30 → 2 min | 40 → 3 min |
| **Mandrake Decoction** — Health restored over time | +50 | +50 | +75 | +75 |
| Mandrake Decoction — Vitality | 0 → +3 | +1 → +3 | +2 → +3 | +3 |
| Mandrake Decoction — Stamina lost to unblocked hits | 0 | 0 | 0 | −10% |
| Mandrake Decoction — duration | 32 → 3 min | 32 → 3 min | 32 → 3 min | 32 → 3 min |

Fox keeps faster reading at regular, Strong and Henry's quality. Its durations correspond to 12, 24, 24 and 48 in-game hours. Painkiller Brew keeps its injury suppression. All tiers of Anti-inflammatory Potion use `strength` in place of the misspelled `strenght`.

### Alcohol in combat potions

All eight combat potions contain alcohol. Values below are the item's `AlcoholContent`.

| Potions | Weak | Regular | Strong | Henry's |
| --- | ---: | ---: | ---: | ---: |
| Artemisia | 5 → 12 | 4 → 10 | 3 → 8 | 2 → 6 |
| Aqua Vitalis, Buck's Blood, Painkiller Brew, Bowman's Brew, Embrocation, St. Roch's Potion, Mandrake Decoction | 0 → 12 | 0 → 10 | 0 → 8 | 0 → 6 |

Intoxication and Drinking XP follow the game's normal rules. Enhanced Mixture restores up to 10 Health per dose.

### Recovery, sleep and survival

| Effect | Weak | Regular | Strong | Henry's |
| --- | --- | --- | --- | --- |
| **Cockerel** — instant Energy from effect | +10 → 0 | +20 → 0 | 0 | 0 |
| Cockerel — Energy consumption | 0 → −3% | 0 → −4% | −20% → −5% | −50% → −10% |
| Cockerel — duration | 10 → 30 min | 10 → 45 min | 48 → 60 min | 96 → 90 min |
| **Nighthawk** — Vision | +50% → +5% | +50% → +10% | +50% → +15% | +50% → +20% |
| Nighthawk — Energy consumption | 0 | −25% → −5% | −50% → −8% | −100% → −10% |
| Nighthawk — movement speed | 0 | 0 → +2% | 0 → +3% | 0 → +5% |
| Nighthawk — duration | 10 → 20 min | 15 → 20 min | 20 min | 25 → 20 min |
| **Chamomile Decoction** — healing during sleep | ×2 → ×1.05 | ×3 → ×1.10 | ×4 → ×1.15 | ×5 → ×1.20 |
| Chamomile Decoction — Energy recovery during sleep | ×1 | ×1 | ×2 → ×1.10 | ×3 → ×1.15 |
| Chamomile Decoction — duration | 48 min | 96 → 60 min | 96 → 75 min | 192 → 90 min |
| **Digestive Potion** — Nourishment from effect | −20 → −10 | −20 → −15 | −20 | −30 → −25 |
| Digestive Potion — Vitality | 0 | +1 | +2 | +3 |
| Digestive Potion — duration | 20 s | 10 → 30 min | 10 → 45 min | 20 → 60 min |
| **Hair o' the Dog** — intoxication reduction `apa` | +0.05 → +0.04 | +0.08 → +0.06 | +1 → +0.10 | +1 → +0.20 |
| Hair o' the Dog — duration | 30 s | 30 s | 60 s | 8 → 30 min |
| **Saviour Schnapps** — Health | 0 | +10 | +20 | +30 |
| Saviour Schnapps — Strength, Agility and Vitality | 0 | +1 → 0 | +2 → 0 | +3 → 0 |
| Saviour Schnapps — AlcoholContent | 6 → 12 | 5 → 10 | 4 → 8 | 4 → 6 |
| Saviour Schnapps — healing duration | — | 180 s | 300 s | 480 s |

- Weak and regular Cockerel slow Energy loss instead of restoring Energy directly.
- Nighthawk keeps night vision (`owl +1`) and the original fade. Its 20 real minutes correspond to 5 in-game hours at default speed. Movement speed uses `rms`.
- Digestive Potion still cures food poisoning. Strong and Henry's cure all poisoning (`pim = 1`).
- Regular, Strong and Henry's Hair o' the Dog still cure hangovers. Henry's also suppresses alcoholism symptoms for 30 minutes.
- Saviour Schnapps still saves the game and keeps its original healing at every quality.

### Poisons and perfumes

| Effect | Weak | Regular | Strong | Henry's |
| --- | --- | --- | --- | --- |
| **Bane Poison** — total Health damage | 110 → 35 | 110 → 50 | 110 → 65 | 110 → 80 |
| Bane Poison — damage duration | 60 s | 45 → 50 s | 30 → 40 s | 15 → 30 s |
| **Lion** — Charisma | +3 → +2 | +4 → +3 | +7 → +4 | +10 → +5 |
| Lion — duration | 3 → 30 min | 4 → 35 min | 5 → 40 min | 10 → 45 min |
| **Mintha** — Charisma | +1 | +2 | +3 | +5 → +4 |
| Mintha — duration | 20 → 35 min | 20 → 45 min | 30 → 50 min | 40 → 60 min |
| **Ether** — Vitality | +1 | +2 | +3 | +5 → +4 |
| Ether — Charisma | −3 | −1 → −2 | −1 | 0 |
| Ether — duration | 10 → 30 min | 15 → 45 min | 96 → 75 min | 30 → 90 min |

Bane Poison values apply to weapon coatings and ingestion. Three quest variants of Kuba's potion retain 110 damage over 60 seconds. Dollmaker Poison and Lullaby keep their original effects. Mixing perfumes gives −7 Charisma for Lion and −5 for Mintha and Ether.

### Direct Energy and Nourishment

Positive `RefreshBenefit` and `NutritionBenefit` are removed from potions, including quest and DLC variants. Values separated by slashes follow Weak / regular / Strong / Henry's. A single value applies to every available tier.

| Potion | NutritionBenefit | RefreshBenefit |
| --- | --- | --- |
| Artemisia | 7/5/3/3 → 0 | 5/10/10/15 → 0 |
| Bowman's Brew | 7/5/3/3 → 0 | 3/3/5/5 → 0 |
| Embrocation | 7/5/3/3 → 0 | 1/3/5/7 → 0 |
| Buck's Blood | 7/5/3/3 → 0 | 6/6/6/6 → 0 |
| Aqua Vitalis | 7/5/3/3 → 0 | 4/4/4/4 → 0 |
| Painkiller Brew | 7/5/3/3 → 0 | 4/4/4/4 → 0 |
| Quickfinger | 7/5/3/3 → 0 | 4/4/4/4 → 0 |
| Aesop | 7/5/3/3 → 0 | 2/3/5/7 → 0 |
| Fox | 7/5/3/3 → 0 | 0/2/4/8 → 0 |
| Cockerel | 7/5/3/3 → 0 | 10/20/20/30 → 0 |
| Nighthawk | 7/5/3/3 → 0 | 5/5/10/15 → 0 |
| Chamomile Decoction | 7/5/3/3 → 0 | 5/10/15/20 → 0 |
| Marigold Decoction | 7/5/3/3 → 0 | 4/4/4/4 → 0 |
| Mandrake Decoction | 7/7/7/7 → 0 | −3 at every tier (unchanged) |
| Hair o' the Dog | 0 | 0/3/5/10 → 0 |
| Digestive Potion | −20/−20/−20/−30 → −10/−15/−20/−25 | 3/3/5/7 → 0 |
| Lethean Water | 10 → 0 | 0 |
| Unknown potion | 1 → 0 | 0 |
| Fever tonic | 10 → 0 | 0 |

Marigold Decoction keeps its original healing. Digestive Potion has a separate `hunger` effect and item `NutritionBenefit`, both listed above.

## Named equipment

**52 items** in 26 pairs include 16 rings, 16 amulets and 20 weapons. Each pair has a Trosky and a Kuttenberg variant. All stat changes use native item and effect tables.

### Rings

Values are shown as Trosky / Kuttenberg. Charisma uses the raw item value. Prices are base prices in Groschen before trade modifiers.

| Items | Price | Charisma | Effects I / II |
| --- | ---: | ---: | --- |
| Boar's Ring / Tusker's Signet | 450 / 1,400 | 18 / 24 | Melee damage +6% / +10%, attack Stamina cost +25% / +35%, Defense −10% / −15%, ranged attack −6% / −10%. |
| Watchman's Ring / Captain of the Watch's Seal | 420 / 1,350 | 18 / 24 | Stamina cost of blocks and loss from hits −10% / −15%, melee damage −10% / −15%. |
| Brawler's Nail / Butchers' Signet | 300 / 1,000 | 18 / 24 | Unarmed +3 / +4, Swords, Heavy Weapons, Polearms and Marksmanship −3 / −4. |
| Bird's Eye Ring / Falcon's Eye | 490 / 1,650 | 18 / 24 | Aiming Stamina drain −15% / −20%, ranged attack −10% / −15%. |
| Little Key Ring / Midnight Locksmith's Ring | 500 / 1,550 | 18 / 18 | Lockpick wear −10% / −15%, lockpicking noise +50% / +75%, pickpocketing time gain rate −20% / −30%. |
| Mouse's Paw / Silent Cat's Ring | 380 / 1,250 | 18 / 24 | Noise −15% / −25%, Visibility +0.15 / +0.25 and Conspicuousness +0.10 / +0.15 (raw values). |
| Good Neighbour's Ring / Peacemaker's Seal | 550 / 1,700 | 18 / 24 | Persuasion +2 / +3, Intimidation −3 / −4, Impression −2 / −3. |
| Inkwell Ring / Librarian's Signet | 500 / 1,600 | 18 / 24 | Reading quality +10% / +15%, Energy consumption +20% / +30%. |

### Amulets

| Items | Price | Charisma | Effects I / II |
| --- | ---: | ---: | --- |
| Pierced Cross / Veteran's Cross | 650 / 1,900 | 10 / 20 | Health damage from hits −8% / −12%, Stamina loss from hits +20% / +30%. |
| Patient's Pendant / Stubborn Man's Pendant | 430 / 1,450 | 10 / 17 | Max Stamina +10% / +15%, Stamina regeneration −20% / −25%. |
| Fasting Beads / Penitent's Beads | 350 / 1,150 | 12 / 20 | Nourishment consumption −15% / −25%, Energy recovery during sleep −15% / −25%. |
| Copper Jay / Silver Owl | 390 / 1,300 | 10 / 17 | Energy consumption −5% / −10%, Max Stamina −10% / −15%. |
| Horseshoe Charm / Racer's Horseshoe | 450 / 1,500 | 10 / 20 | Horsemanship +2 / +3, Warfare −2 / −3, Henry's carrying capacity −10% / −15%. |
| Hound's Tooth / Wolfhound's Fang | 320 / 1,100 | 10 / 20 | Houndmaster +3 / +4, melee attack −10% / −15%. |
| Herbalist's Pouch / Apothecary's Charm | 550 / 1,800 | 12 / 20 | Potion healing speed +10% / +15%, Health damage from hits +15% / +20%. |
| Honest Word Seal / Benefactor's Medallion | 600 / 2,000 | 12 / 20 | Reputation gains +8% / +10%, reputation losses +35% / +50%. |

Charisma is capped at 18 / 24 for rings and 12 / 20 for amulets, subject to the base model's limits.

### Weapons

All weapons spawn at quality 3 (gold) and 100% condition. Trosky prices use ×1.6 and Kuttenberg ×2 of the base model, rounded to the nearest tenth of a Groschen. The table compares the base model with the named weapon.

| Weapon | Base model | Price in Groschen | Changed stats |
| --- | --- | ---: | --- |
| First Answer | Common longsword | 1,238.9 → 1,982.2 | Attack 120 → 108, Defense 194 → 223 |
| Silent Master | Broad longsword | 2,854.4 → 5,708.8 | Attack 141 → 120, Defense 246 → 295 |
| Dragonfly's Sting | Military sword | 367.3 → 587.7 | Stab 0.95 → 1.026, Slash 1 → 0.85, Defense 127 → 114 |
| Sharp Rejoinder | Basilard | 1,866.2 → 3,732.4 | Stab 0.95 → 1.045, Slash 1 → 0.80, Defense 209 → 178 |
| Butcher's Elbow | Burgher's hunting sword | 213.7 → 341.9 | Stab 0.70 → 0.63, Smash 0.30 → 0.336, Slash 0.80 → 0.68 |
| Butcher's Grip | Falchion | 486.2 → 972.4 | Stab 0.70 → 0.595, Smash 0.45 → 0.5175, Slash 0.80 → 0.64 |
| Nail Puller | Light mace | 573.5 → 917.6 | Attack 93 → 99, Defense 76 → 65, Strength 9 → 11 |
| Doorbreaker | Flanged mace | 1,419.3 → 2,838.6 | Attack 120 → 132, Defense 106 → 85, Strength 16 → 19 |
| Riveter | War hammer | 1,481.7 → 2,370.7 | Stab 0.25 → 0.2875, Smash 1 → 0.90, Defense 114 → 103 |
| Headsman's Beak | Raven's beak | 2,622 → 5,244 | Stab 0.25 → 0.30, Smash 1 → 0.85, Defense 134 → 121 |
| Neighbour's Axe | Bearded axe | 484.6 → 775.4 | Slash 0.80 → 0.864, Smash 0.40 → 0.32, Defense 94 → 80 |
| Quarrelmaker | Executioner's axe | 1,426.8 → 2,853.6 | Slash 0.80 → 0.88, Smash 0.40 → 0.30, Defense 134 → 114 |
| The Gate | Voulge | 648.8 → 1,038.1 | Stab 0.70 → 0.756, Slash 1 → 0.85, Smash 0.50 → 0.45 |
| The Bulwark | Guisarme | 1,013.4 → 2,026.8 | Stab 0.70 → 0.77, Slash 1 → 0.80, Smash 0.50 → 0.425 |
| Quiet String | Ash hunting bow | 1,494 → 2,390.4 | Power 155 → 140, Strength 13 → 10, Agility 9 → 7, Weight 3 → 2.4 |
| Woodland Whisper | Cuman chief's bow | 1,781 → 3,562 | Power 200 → 176, Strength 12 → 8, Agility 14 → 11, Weight 3 → 2.25 |
| Thrush | Hunting crossbow | 418.3 → 669.3 | Power 180 → 171, MaxStatus 100 → 85, Weight 3 → 1.95 |
| Swift Thrush | Ornate hunting crossbow | 2,149.7 → 4,299.4 | Power 210 → 193, MaxStatus 100 → 80, Weight 3 → 1.5 |
| Long Argument | Heavy crossbow | 2,317 → 3,707.2 | Strength 1 → 10, Agility 1 → 5, MaxStatus 100 → 140, Weight 3 → 4.2 |
| Town Gate | Reinforced heavy crossbow | 2,046.7 → 4,093.4 | Strength 1 → 15, Agility 1 → 7, MaxStatus 100 → 160, Weight 3 → 4.8 |

Stab, Slash and Smash refer to `AttackModStab`, `AttackModSlash` and `AttackModSmash`. Strength and Agility are requirements. MaxStatus is durability and Power is ranged weapon power.

### Availability and rarity

- 41 specialist merchants (18 in Trosky and 23 in Kuttenberg) rotate their stock every 7 in-game days.
- Trosky merchants stock one random item matching their trade. Kuttenberg merchants stock one, or two if their pool has more than two options.
- Six stashes have fixed rewards, three per region.
- Ten containers (4 in Trosky and 6 in Kuttenberg) have random rewards. The chance is 10% for one piece of jewelry and 5% for one weapon where eligible. Seven containers roll both pools independently.
- Four regional bandit and Cuman leader presets have a 1.5% chance to carry one random named item of the local tier.

| Guaranteed item | Region | Stash preset |
| --- | --- | --- |
| Boar's Ring | Trosky | `inventory_poi_kumanskaDruzina_chest` |
| Quiet String | Trosky | `inventory_poi_pytlackyTaborSVyhlidkou_chest` |
| Hound's Tooth | Trosky | `inventory_tsem_poacherFishStash` |
| Midnight Locksmith's Ring | Kuttenberg | `inventory_poi_skladPaseraku_chest` |
| Captain of the Watch's Seal | Kuttenberg | `inventory_kkut_chestInLonelyGuardTower` |
| The Bulwark | Kuttenberg | `inventory_kopa_metalTreasureChest` |

[Item lore, locations and build notes in Russian](docs/unique-items.md)

## Build and compatibility

Version 1.0.0 uses mod ID `kingdomcomerefined`. The release includes 16 table patches, 52 named items, 23 quest graphs with new rewards, 30 permanent quest rewards and 467 strings per language.

A new game is recommended to receive every quest reward. Full playthroughs, branching quest outcomes, Routine and defeat recovery still require in-game testing. See [installation and save compatibility](README.md#installation).

