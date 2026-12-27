"""Build named equipment, its passive native effects, and regional loot tables."""

import json
import re
import sys
import uuid
import xml.etree.ElementTree as ET
from copy import deepcopy
from decimal import Decimal, ROUND_HALF_UP
from pathlib import Path
from zipfile import ZipFile

from kcr_xml import LANGUAGES, add_text, patch_path, read_table, table_parts, write_xml


ID_NAMESPACE = "kingdom_come_refined"  # Retain item and buff UUIDs across the mod rename.
REGIONS = ("tro", "kut")
BUFF_LABELS = {
    "wat": ("Melee weapon attack", "Урон оружием ближнего боя"),
    "wac": ("Attack Stamina cost", "Расход выносливости при атаке"),
    "wde": ("Weapon defence", "Защита оружия"),
    "rat": ("Ranged attack", "Урон дальнобойным оружием"),
    "slh": ("Stamina loss from hits and weapon blocks", "Потеря выносливости при попаданиях и блоках оружием"),
    "sls": ("Shield-block Stamina cost", "Расход выносливости при блоке щитом"),
    "weapon_unarmed": ("Unarmed", "Бой без оружия"),
    "weapon_sword": ("Swords", "Владение мечом"),
    "heavy_weapons": ("Heavy Weapons", "Владение тяжелым оружием"),
    "weapon_large": ("Polearms", "Владение древковым оружием"),
    "marksmanship": ("Marksmanship", "Меткость"),
    "ard": ("Bow aiming Stamina drain", "Расход выносливости при натянутом луке"),
    "pds": ("Lockpick wear", "Износ отмычек"),
    "lpn": ("Lockpicking noise", "Шум при вскрытии замков"),
    "pct": ("Pickpocket time gain rate", "Скорость накопления времени при карманной краже"),
    "noi": ("Noise", "Шум"),
    "vib": ("Visibility (internal value)", "Заметность внешнего вида (внутреннее значение)"),
    "con": ("Conspicuousness (internal value)", "Приметность (внутреннее значение)"),
    "prs": ("Persuasion", "Убеждение"),
    "drd": ("Intimidation", "Запугивание"),
    "imp": ("Impression", "Впечатление"),
    "erq": ("Reading quality", "Качество чтения"),
    "exh": ("Energy consumption", "Расход энергии"),
    "hlh": ("Health damage from hits", "Урон здоровью от попаданий"),
    "mst": ("Maximum Stamina", "Максимальная выносливость"),
    "srg": ("Stamina regeneration", "Восстановление выносливости"),
    "dig": ("Nourishment consumption", "Расход сытости"),
    "ser": ("Energy recovery during sleep", "Восстановление энергии во время сна"),
    "horse_riding": ("Horsemanship", "Верховая езда"),
    "fencing": ("Warfare", "Ведение боя"),
    "cap": ("Carrying capacity", "Грузоподъемность"),
    "houndmaster": ("Houndmaster", "Псарь"),
    "psp": ("Healing potion speed", "Скорость восстановления здоровья от зелий"),
    "grm": ("Reputation gains", "Прирост репутации"),
    "brm": ("Reputation losses", "Потеря репутации"),
}
WEAPON_LABELS = {
    "Attack": ("Attack", "Урон"),
    "AttackModStab": ("Stab damage", "Колющий урон"),
    "AttackModSlash": ("Slash damage", "Рубящий урон"),
    "AttackModSmash": ("Blunt damage", "Дробящий урон"),
    "Defense": ("Defence", "Защита"),
    "StrReq": ("Strength requirement", "Требуемая сила"),
    "AgiReq": ("Agility requirement", "Требуемая ловкость"),
    "Weight": ("Weight", "Вес"),
    "MaxStatus": ("Durability", "Прочность"),
    "Power": ("Power", "Мощность"),
}
INTEGER_WEAPON_FIELDS = {"Attack", "Defense", "StrReq", "AgiReq", "MaxStatus", "Power"}


def new_id(kind, name):
    return str(uuid.uuid5(uuid.NAMESPACE_URL, f"{ID_NAMESPACE}/{kind}/{name}"))


def read_patch(output, part, source):
    path = patch_path(output, part)
    if path.exists():
        return ET.parse(path).getroot()
    root = ET.Element(source.tag, source.attrib)
    ET.SubElement(root, source[0].tag, source[0].attrib)
    return root


def decimal(value):
    return Decimal(str(value))


def number(value):
    return format(decimal(value).normalize(), "f")


def signed(value):
    return ("+" if value >= 0 else "") + number(value)


def percent(factor):
    return signed((decimal(factor) - 1) * 100) + "%"


def jewelry_effect_text(params, language):
    lines = []
    for param in params.split(","):
        match = re.fullmatch(r"(\w+)([*+-])(\d+(?:\.\d+)?)", param)
        if match is None:
            raise ValueError(f"Unsupported named item parameter {param}")
        stat, operator, value = match.groups()
        label = BUFF_LABELS[stat][language]
        change = percent(value) if operator == "*" else operator + value
        lines.append(f"{label} {change}")
    return "<br/>".join(lines)


def weapon_effect_text(tier, language):
    lines = []
    for field, factor in tier["multiply"].items():
        if decimal(factor) != 1:
            lines.append(f"{WEAPON_LABELS[field][language]} {percent(factor)}")
    for field, delta in tier["add"].items():
        lines.append(f"{WEAPON_LABELS[field][language]} {signed(delta)}")
    for field, value in tier["set"].items():
        lines.append(f"{WEAPON_LABELS[field][language]} {number(value)}")
    return "<br/>".join(lines)


def read_inventory_presets(archive):
    return {preset.get("Name"): preset
            for _, rows in table_parts(archive, "item/InventoryPreset") for preset in rows}


def jewelry_component_parents(components, source):
    # Preserve the native Clothing hierarchy, body layers and equipment parts.
    target = components[0]
    original = source[0]
    for name in ("Male", "Clothing", "Decoration"):
        original = original.find(f'Component[@Name="{name}"]/DerivedComponents')
        if original is None:
            raise ValueError(f"Missing native clothing component {name}")
        target = ET.SubElement(ET.SubElement(target, "Component", Name=name), "DerivedComponents")
    parents = {}
    for kind, archetype in (("ring", "80"), ("necklace", "82")):
        name = kind.capitalize()
        clothing = original.find(f'Clothing[@Name="{name}"]')
        if clothing is None or clothing.get("ArmorArchetypeId") != archetype or clothing.get("ArmorType") != name:
            raise ValueError(f"Unexpected native {name} clothing archetype")
        parents[kind] = ET.SubElement(ET.SubElement(target, "Clothing", Name=name), "DerivedComponents")
    return parents


def weapon_values(item):
    attack = decimal(item.get("Attack", "0"))
    return [attack * decimal(item.get("AttackMod" + kind, "0")) for kind in ("Stab", "Slash", "Smash")] + [
        decimal(item.get("Defense", "0")), decimal(item.get("Power", "0"))]


def apply_weapon_stats(item, tier):
    for field, factor in tier["multiply"].items():
        value = decimal(item.get(field)) * decimal(factor)
        if field in INTEGER_WEAPON_FIELDS:
            value = value.quantize(Decimal("1"), rounding=ROUND_HALF_UP)
        item.set(field, number(value))
    for field, delta in tier["add"].items():
        item.set(field, number(decimal(item.get(field)) + decimal(delta)))
    for field, value in tier["set"].items():
        item.set(field, number(value))


def add_preset_item(preset, item):
    # Jewellery has a fixed quality; all named weapons are generated at gold
    # quality and in sound condition, including loot found in worn containers.
    ET.SubElement(preset, "PresetItem", Name=item.get("Name"), Amount="1",
                  Quality="1" if item.tag == "Armor" else "3", Condition="1")


def add_reference(preset, name, weight=None):
    attrs = {"Name": name}
    if weight is not None:
        attrs["Weight"] = number(weight)
    ET.SubElement(preset, "InventoryPresetRef", attrs)


def build_inventory_presets(archive, output, config, generated):
    source = read_table(archive, "item/InventoryPreset")
    patch = read_patch(output, "item/InventoryPreset", source)
    presets = read_inventory_presets(archive)
    if "inventory_empty" not in presets or len(presets["inventory_empty"]):
        raise ValueError("Missing empty native inventory preset")
    patched = {}
    offered = set()

    def new_preset(name, mode, **attrs):
        if name in presets or name in patched:
            raise ValueError(f"Duplicate named equipment preset {name}")
        row = ET.SubElement(patch[0], "InventoryPreset", Name=name, Mode=mode, **attrs)
        patched[name] = row
        return row

    def extend(name):
        if name not in presets or presets[name].get("Mode", "All") != "All":
            raise ValueError(f"Inventory preset {name} does not select all its contents")
        if name not in patched:
            patched[name] = ET.SubElement(patch[0], "InventoryPreset", Name=name)
        return patched[name]

    def chance_preset(name, pool, chance):
        row = new_preset(name, "OneChild")
        add_reference(row, "inventory_empty", 100 - chance)
        add_reference(row, pool, chance)
        return name

    for region in REGIONS:
        data = config["regions"][region]
        entries = generated[region]
        for profile, merchants in data["shops"].items():
            if not merchants:
                continue
            candidates = [item for family, item in entries if profile in family["shops"]]
            if not candidates:
                raise ValueError(f"Empty merchant pool {region}/{profile}")
            # Two items in larger city pools; small specialist pools still
            # offer one item at a time, or the sole candidate if there is one.
            count = 2 if region == "kut" and len(candidates) > 2 else 1
            pool_name = f"kcr_stock_{region}_{profile}"
            pool = new_preset(pool_name, "AmountCount", ModeValue=str(count)) if count > 1 else new_preset(pool_name, "OneChild")
            for item in candidates:
                add_preset_item(pool, item)
                offered.add(item.get("Name"))
            for merchant in merchants:
                add_reference(extend(merchant), pool_name)

        by_family = {family["id"]: item for family, item in entries}
        for stash, family_id in data["fixed_loot"].items():
            add_preset_item(extend(stash), by_family[family_id])

        pools = {}
        for category, chance in (("jewelry", 10), ("weapon", 5), ("trophy", Decimal("1.5"))):
            name = f"kcr_loot_{region}_{category}"
            pool = new_preset(name, "OneChild")
            for family, item in entries:
                if category == "trophy" or (category == "weapon") == (family["kind"] == "weapon"):
                    add_preset_item(pool, item)
            pools[category] = chance_preset(name + "_chance", name, chance)
        for stash, categories in data["random_loot"].items():
            for category in categories:
                add_reference(extend(stash), pools[category])
        for leader in data["trophies"]:
            add_reference(extend(leader), pools["trophy"])

    expected = {item.get("Name") for entries in generated.values() for _, item in entries}
    if offered != expected:
        raise ValueError(f"Named items missing from merchant pools: {expected - offered}")
    write_xml(patch, patch_path(output, "item/InventoryPreset"))


def add_jewelry_shop_filters(archive, output, config, types):
    source = read_table(archive, "shop/shop")
    patch = read_patch(output, "shop/shop", source)
    shops = {row.get("shop_id"): row for row in patch[0]}
    valid_presets = {row.get("inventory_preset") for row in source[0] if row.get("restock_period") == "7"}
    selected = {preset for region in config["regions"].values() for presets in region["shops"].values() for preset in presets}
    if not selected <= valid_presets:
        raise ValueError(f"Missing seven-day merchant presets: {selected - valid_presets}")

    # Shop filters use ArmorType (not ArmorArchetypeId). The vanilla Spectacles
    # type has its own filter despite occupying the Necklace archetype. Give
    # each new type the same terms offered for its parent jewellery type.
    for original in source[0]:
        shop = shops.get(original.get("shop_id"), original)
        rules = {rule.get("filter"): rule for rule in shop.findall("ShopItemFilter")}
        additions = []
        for kind, names in types.items():
            inherited = rules.get(f"armor.{kind.capitalize()}.*")
            if inherited is None:
                continue
            for name in names:
                pattern = f"armor.{name}.*"
                if pattern not in rules:
                    clone = deepcopy(inherited)
                    clone.set("filter", pattern)
                    additions.append(clone)
        if additions:
            if shop is original:
                shop = deepcopy(original)
                patch[0].append(shop)
            shop.extend(additions)
    write_xml(patch, patch_path(output, "shop/shop"))


def build(game, output, source, localization):
    config = json.loads((source / "unique_items.json").read_text(encoding="utf-8"))
    localizations = {language: ET.parse(localization / f"{language}.xml").getroot() for language in LANGUAGES}
    with ZipFile(game / "Data/Tables.pak") as archive:
        item_source = read_table(archive, "item/item")
        armor_source = read_table(archive, "item/armor_type")
        component_source = read_table(archive, "Character/CharacterComponent")
        buff_source = read_table(archive, "rpg/buff")
        items = read_patch(output, "item/item", item_source)
        armors = read_patch(output, "item/armor_type", armor_source)
        components = read_patch(output, "Character/CharacterComponent", component_source)
        buffs = read_patch(output, "rpg/buff", buff_source)
        parents = jewelry_component_parents(components, component_source)
        vanilla = {row.get("Name"): row for row in item_source[0]}
        armor_types = {row.get("Name"): row for row in armor_source[0]}
        armor_ids = {int(row.get("Id")) for row in armor_source[0]}
        known_names, known_ids = set(), set()
        maxima = {}
        known_buff_ids = set()
        native_params = {row.get("skill_name") for row in read_table(archive, "rpg/skill")[0]}
        for part, rows in table_parts(archive, "item/item"):
            for row in rows:
                known_names.add(row.get("Name"))
                known_ids.add(row.get("Id"))
                if (row.tag in ("MeleeWeapon", "MissileWeapon") and row.get("IsQuestItem") != "true"
                        and int(row.get("MaxQuality", "1")) >= 3 and "test" not in part.lower()):
                    key = row.get("Class")
                    maxima[key] = [max(a, b) for a, b in zip(maxima.get(key, [0] * 5), weapon_values(row))]
        for _, rows in table_parts(archive, "rpg/buff"):
            for row in rows:
                known_buff_ids.add(row.get("buff_id"))
                native_params.update(re.findall(r"(?:^|[,; ])(\w+)\s*[*+%<>=-]", row.get("buff_params", "")))
        known_buff_ids.update(row.get("buff_id") for row in buffs[0])
        generated = {region: [] for region in REGIONS}
        custom_types = {kind: [] for kind in parents}

        for family in config["families"]:
            kind = family["kind"]
            if len(family["tiers"]) != len(REGIONS) or kind not in (*parents, "weapon"):
                raise ValueError(f"Invalid named equipment family: {family['id']}")
            for index, (region, tier) in enumerate(zip(REGIONS, family["tiers"])):
                name = f"kcr_{family['id']}_{region}"
                identifier = new_id("item", name)
                if name in known_names or identifier in known_ids:
                    raise ValueError(f"Duplicate item: {name}")
                known_names.add(name)
                known_ids.add(identifier)
                item = deepcopy(vanilla[tier["base"]])
                if item.get("IsQuestItem") == "true":
                    raise ValueError(f"Quest item used as a named equipment model: {tier['base']}")
                name_key = "ui_nm_" + name
                info_key = "ui_in_" + name
                item.attrib.update(Id=identifier, Name=name, UIName=name_key, UIInfo=info_key)
                if kind == "weapon":
                    if item.tag not in ("MeleeWeapon", "MissileWeapon") or int(item.get("MaxQuality", "1")) < 3:
                        raise ValueError(f"Invalid golden weapon model: {tier['base']}")
                    apply_weapon_stats(item, tier)
                    price = (decimal(item.get("Price")) * (Decimal("1.6") if index == 0 else 2)).quantize(Decimal("1"), rounding=ROUND_HALF_UP)
                    item.set("Price", number(price))
                    # Check the agreed balance ceiling against the retail
                    # weapon class. The model, animations and class stay native.
                    if any(a > b for a, b in zip(weapon_values(item), maxima[item.get("Class")])):
                        raise ValueError(f"Named weapon exceeds retail class maximum: {name}")
                else:
                    original_type = kind.capitalize()
                    if item.tag != "Armor" or item.get("Clothing") != original_type:
                        raise ValueError(f"Wrong jewellery model: {tier['base']}")
                    armor_id = int(tier["armor_type_id"])
                    if armor_id in armor_ids or name in armor_types:
                        raise ValueError(f"Duplicate armor type: {name}/{armor_id}")
                    armor_ids.add(armor_id)
                    buff_id = new_id("buff", name)
                    if buff_id in known_buff_ids:
                        raise ValueError(f"Duplicate jewellery effect: {name}")
                    known_buff_ids.add(buff_id)
                    params = tier["buff"]
                    codes = set(re.findall(r"(?:^|,)(\w+)[*+-]", params))
                    if not codes <= native_params:
                        raise ValueError(f"Unknown native effect parameters: {codes - native_params}")
                    armor = deepcopy(armor_types[original_type])
                    armor.attrib.update(Id=str(armor_id), Name=name, EquipBuffId=buff_id)
                    armors[0].append(armor)
                    custom_types[kind].append(name)
                    ET.SubElement(parents[kind], "Clothing", Name=name, ArmorType=name,
                                  ArmorArchetypeId="80" if kind == "ring" else "82")
                    # Use the original jewellery visuals and modest Charisma,
                    # so the choice is driven by the special effect.
                    charisma_cap = (18, 24) if kind == "ring" else (12, 20)
                    item.attrib.update(Clothing=name, RPGBuffWeight="1", Price=str(tier["price"] * 10),
                                       Charisma=str(min(int(item.get("Charisma", "0")), charisma_cap[index])))
                    ET.SubElement(buffs[0], "buff", {
                        "buff_id": buff_id, "buff_name": name, "buff_class_id": "12",
                        "buff_exclusivity_id": "1", "buff_lifetime_id": "0", "duration": "-1",
                        "implementation": "Cpp:EquippableItemWeighted", "is_persistent": "true",
                        "buff_ui_name": name_key, "buff_desc": name + "_buff_desc",
                        "buff_ui_type_id": "1", "buff_ui_visibility_id": "2", "icon_id": "perk_artisan",
                        "buff_params": params,
                    })
                items[0].append(item)
                generated[region].append((family, item))
                for language_index, language in enumerate(LANGUAGES):
                    effect = weapon_effect_text(tier, language_index) if kind == "weapon" else jewelry_effect_text(tier["buff"], language_index)
                    root = localizations[language]
                    add_text(root, name_key, tier["name"][language])
                    add_text(root, info_key, tier["lore"][language] + "<br/><br/>" + effect)
                    if kind != "weapon":
                        add_text(root, name + "_buff_desc", effect)

        write_xml(items, patch_path(output, "item/item"))
        write_xml(armors, patch_path(output, "item/armor_type"))
        write_xml(components, patch_path(output, "Character/CharacterComponent"))
        write_xml(buffs, patch_path(output, "rpg/buff"))
        build_inventory_presets(archive, output, config, generated)
        add_jewelry_shop_filters(archive, output, config, custom_types)
    for language, root in localizations.items():
        write_xml(root, localization / f"{language}.xml")
    print(f"Named equipment: {sum(len(entries) for entries in generated.values())} items in two regional tiers.")


if __name__ == "__main__":
    build(*map(Path, sys.argv[1:]))
