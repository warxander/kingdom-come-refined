"""Compare native and packaged perk links and UI text. No game process required."""

import argparse
import io
import re
import xml.etree.ElementTree as ET
from pathlib import Path
from zipfile import ZipFile

from kcr_xml import LANGUAGES, MOD_ID, read_table, table_parts

NUMBSKULL = "perk_hardcore_numbskull_desc"


def index(rows, field):
    result = {}
    for row in rows:
        key = row.get(field)
        if not key or key in result:
            raise ValueError(f"Missing or duplicate {field}: {key}")
        result[key] = row.attrib
    return result


def localization(archive, filename):
    return {row[0].text: row[2].text or "" for row in ET.fromstring(archive.read(filename))
            if len(row) == 3}


def numbers(text):
    text = re.sub(r"(?<=\d),(?=\d)", ".", text.replace("&nbsp;", " "))
    return sorted(re.findall(r"\d+(?:\.\d+)?%?", re.sub(r"\s+%", "%", text)))


def review(label, perks, buffs, links, texts, ids, quiet):
    # Compare numeric tokens as hints only. Translations may spell out a number
    # or share one value between several attributes.
    findings = set()
    keys = set()
    for pid in ids:
        perk = perks[pid]
        for field in ("parent_id", "metaperk_id"):
            if perk.get(field) and perk[field] not in perks:
                raise ValueError(f"{pid}: missing {field} {perk[field]}")
        keys.add(perk["perk_ui_name"])
        if perk.get("perk_ui_desc"):
            keys.add(perk["perk_ui_desc"])
        else:
            findings.add(f"{perk['perk_name']}: no description field")
    for pid, bid in links:
        if pid not in perks or bid not in buffs:
            raise ValueError(f"Missing perk or buff for {pid} -> {bid}")
    for buff in buffs.values():
        if buff["buff_name"].startswith(("perk_", "item_one_hand_longsword", "kcr_exploration")):
            if buff.get("buff_desc"):
                keys.add(buff["buff_desc"])
    for key in keys:
        values = []
        for lang in LANGUAGES:
            value = texts[lang].get(key, "").strip()
            if not value:
                raise ValueError(f"Missing {lang} text: {key}")
            if value.count("<p>") != value.count("</p>"):
                findings.add(f"{key}: unbalanced paragraphs ({lang})")
            # Numbskull intentionally repeats its sentence in both languages.
            if key != NUMBSKULL and re.fullmatch(r"(.{8,})\s+\1", value):
                findings.add(f"{key}: repeated text ({lang})")
            values.append(numbers(value))
        if values[0] != values[1]:
            findings.add(f"{key}: compare EN {values[0]} / RU {values[1]}")
    if quiet:
        return
    print(f"{label}: {len(ids)} perks, {len(keys)} distinct UI keys per language")
    for message in sorted(findings):
        print("  " + message)


def check_balance(perks, buffs, links, texts):
    # Resolve hidden effects through the actual packaged metaperk relationships.
    checks = {
        "perk_they_will_never_know_desc": ("perk_they_will_never_know", "uva=1,uab*1.33", ["33%"]),
        "perk_trustworthypartner_desc": ("perk_trustworthy_partner", "sks+0.5", []),
        "perk_eagle_eye_desc": ("perk_eagle_eye", "ptw*0.5", ["3"]),
        "perk_cistota_pul_zdravi_desc": ("perk_cistota_pul_zdravi", "shr*1.25", ["25%"]),
        "perk_the_hammer_and_the_anvil_desc": ("perk_the_hammer_and_the_anvil", "acm+0.075", ["7.5%"]),
        NUMBSKULL: ("perk_hardcore_numbskull", "xpm*0.6", ["40%", "40%"]),
        "perk_hranicarsky_beh_desc": ("perk_hranicarsky_beh", "srg*1.5", ["6"]),
        "perk_heartseeker_ii_desc": ("perk_heartseeker_ii", "dth*1.15", ["25%"]),
    }
    for key, (name, params, expected) in checks.items():
        for lang in LANGUAGES:
            if numbers(texts[lang][key]) != expected:
                raise ValueError(f"{lang}: unexpected numbers in {key}")
        visibility, exclusions = "2", [""]
        if key == NUMBSKULL:
            visibility, exclusions = "1", ["1", "2"]  # Original and Normal-only copy.
        matches = [p for p in perks.values() if p.get("perk_ui_desc") == key and p["visibility"] == visibility]
        if sorted(p.get("exclude_in_game_mode", "") for p in matches) != exclusions:
            raise ValueError(f"{key}: unexpected perk visibility or game mode")
        for perk in matches:
            check_effect(perk["perk_id"], name, params, perks, buffs, links)
    print(f"{len(checks)} KCR perk checks passed.")


def check_effect(pid, name, params, perks, buffs, links):
    children = {i for i, p in perks.items() if p.get("metaperk_id") == pid}
    effects = [buffs[b] for p, b in links if p in children or p == pid]
    effect, = (b for b in effects if b["buff_name"] == name)
    if effect["buff_params"].replace(" ", "") != params:
        raise ValueError(f"{name}: unexpected modifiers")
    if name == "perk_eagle_eye" and effect["duration"] != "3":
        raise ValueError("Eagle Eye duration changed")
    if name == "perk_cistota_pul_zdravi" and (
            effect["implementation"] != "Cpp:IsClean" or children != {"b3d90d8e-18b0-4c06-8fe6-3b69b2eedf0b"}):
        raise ValueError("Next to Godliness should only grant the clean sleep effect")


def main(game, release, quiet=False):
    texts = {}
    for lang in LANGUAGES:
        with ZipFile(game / "Localization" / f"{lang}_xml.pak") as archive:
            texts[lang] = localization(archive, "text_ui_soul.xml")
    with ZipFile(game / "Data/Tables.pak") as archive:
        perks = index((p for _, rows in table_parts(archive, "rpg/perk") for p in rows), "perk_id")
        buffs = index((b for _, rows in table_parts(archive, "rpg/buff") for b in rows), "buff_id")
        links = [(e.get("perk_id"), e.get("buff_id")) for e in read_table(archive, "rpg/perk_buff")[0]]
    ids = {i for i, p in perks.items() if p["visibility"] in ("1", "2")}
    review("Vanilla", perks, buffs, links, texts, ids, quiet)
    with ZipFile(release) as bundle:
        with ZipFile(io.BytesIO(bundle.read(f"{MOD_ID}/Data/{MOD_ID}.pak"))) as pak:
            perk_patch = index(read_table(pak, f"rpg/perk__{MOD_ID}")[0], "perk_id")
            buff_patch = index(read_table(pak, f"rpg/buff__{MOD_ID}")[0], "buff_id")
            if any(p.get("game_mode_name") != "normal" for p in read_table(pak, f"game_mode__{MOD_ID}")[0]):
                raise ValueError("Only Normal may be patched")
            if any(perks.get(pid, {}).get("exclude_in_game_mode") == "1" for pid in perk_patch):
                raise ValueError("Hardcore-only perks must remain unchanged")
            if any(buffs.get(bid, {}).get("buff_name", "").startswith("perk_hardcore_") for bid in buff_patch):
                raise ValueError("Hardcore perk buffs must remain unchanged")
            perks.update(perk_patch)
            buffs.update(buff_patch)
            links.extend((e.get("perk_id"), e.get("buff_id"))
                         for e in read_table(pak, f"rpg/perk_buff__{MOD_ID}")[0])
        for lang in LANGUAGES:
            with ZipFile(io.BytesIO(bundle.read(f"{MOD_ID}/Localization/{lang}_xml.pak"))) as pak:
                patch = localization(pak, f"text__{MOD_ID}.xml")
                if any(key.startswith("perk_hardcore_") for key in patch):
                    raise ValueError(f"{lang}: keep the original Hardcore perk text")
                texts[lang].update(patch)
    ids.update(i for i, p in perks.items() if p["visibility"] in ("1", "2"))
    review("KCR (including former purchases)", perks, buffs, links, texts, ids, quiet)
    check_balance(perks, buffs, links, texts)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("game", type=Path)
    parser.add_argument("release", type=Path, nargs="?",
                        default=Path(__file__).resolve().parents[1] / "dist/KingdomComeRefined.zip")
    parser.add_argument("--quiet", action="store_true", help="Skip informational translation differences")
    args = parser.parse_args()
    main(args.game, args.release, args.quiet)
