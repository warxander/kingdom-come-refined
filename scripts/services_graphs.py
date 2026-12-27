"""Build service dialogues and the gameplay hooks from the installed 1.5.6 data."""

import re
import sys
import uuid
import xml.etree.ElementTree as ET
from pathlib import Path
from zipfile import ZipFile

from kcr_xml import LANGUAGES, add_text, patch_path, read_table, write_xml


BASE = "Quests/Final/Barbora/open_world/"
RESTED = "0648c02b-ebe8-4a77-85a5-23b43f625dc5"
RPG = "wh::rpgmodule"
MATH = "wh::conceptmodule::math"
SOUL = RPG + "::I_Soul"
MENTOR_XP_MULTIPLIERS = {
    "craftsmanship": "xcr", "heavy_weapons": "xhw", "marksmanship": "xma",
    "scholarship": "xsc", "survival": "xsu", "weapon_sword": "xsw",
}


def buff(number):
    return f"b6138ea1-c1d0-45fc-9a20-67a308aa00{number:02d}"


def edge(node, source, destination):
    ET.SubElement(node, "Edge", {"From": source, "To": destination})


class Graph:
    def __init__(self, root):
        self.nodes = root.find(".//Nodes")
        if self.nodes is None:
            raise ValueError("Graph has no Nodes")
        self.index = 0
        self.names = {node.get("Name") for node in self.nodes}

    def node(self, kind, name, constants=None, edges=None, assets=None, **attrs):
        name = "kcr_" + name
        if name in self.names:
            raise ValueError(f"Duplicate node: {name}")
        self.names.add(name)
        self.index += 1
        node = ET.SubElement(self.nodes, kind, Name=name,
                             PositionX=str(6500 + self.index % 5 * 330),
                             PositionY=str(self.index // 5 * 220), **attrs)
        for key, val in (constants or {}).items():
            ET.SubElement(node, "Constant", Name=key, Value=str(val))
        for key, alias in (assets or {}).items():
            ET.SubElement(node, "Asset", Name=key, Alias=alias)
        for key, source in (edges or {}).items():
            edge(node, source, key)
        return name

    def function(self, name, method, namespace=RPG, kind="Function", **kwargs):
        qualified = method if kind == "MemberFunction" else namespace + "::" + method
        return self.node(kind, name, MethodName=qualified, DeclaringType=namespace, **kwargs)

    def normal(self):
        mode = self.function("game_mode", "GetGameMode") + ".GameMode"
        return self.function("normal", "Compare", "Control", TypeT="E_GameMode",
                             constants={"Op": "Equals", "ValueB": "normal"},
                             edges={"ValueA": mode}) + ".bool"

    def tag(self, name, tag, trigger=None, soul=None):
        edges = {"Exec": trigger} if trigger else {}
        if soul:
            edges["Souls"] = soul
        node = self.function(name, "BuffTagCheck",
                             kind="IfFunction" if trigger else "Function",
                             constants={"BuffTag": tag}, edges=edges,
                             assets={} if soul else {"Souls": "player"})
        return node if trigger else node + ".HaveBuffTag"

    def effect(self, name, method, trigger, **constants):
        return self.function(name, method, constants=constants, edges={"Exec": trigger},
                             assets={"Souls": "player"})

    def add_buff(self, name, value, trigger):
        return self.effect(name, "AddBuff", trigger, Buff=value)

    def remove_buff(self, name, value, trigger):
        return self.effect(name, "RemoveBuff", trigger, Buff=value)

    def condition(self, name, condition, trigger):
        return self.node("If", name, edges={"Condition": condition, "Exec": trigger})

    def compare(self, name, left, operator, right, trigger=None):
        edges = {"ValueA": left}
        if trigger:
            edges["Exec"] = trigger
        node = self.function(name, "Compare", "Control",
                             kind="IfFunction" if trigger else "Function", TypeT="float",
                             constants={"Op": operator, "ValueB": right}, edges=edges)
        return node if trigger else node + ".bool"

    def float_math(self, name, method, left, right):
        edges, constants = {}, {}
        for key, value in (("A", left), ("B", right)):
            if isinstance(value, str):
                edges[key] = value
            else:
                constants[key] = value
        return self.function(name, method, MATH, edges=edges, constants=constants) + ".float"

    def convert(self, name, value, source_type="bool"):
        return self.function(name, f"ToFloat({source_type})", "math::conversion",
                             edges={source_type: value}) + ".float"

    def boolean(self, name, method, **edges):
        return self.function(name, method, "math::boolean", edges=edges) + ".bool"


def gameplay(root):
    graph = Graph(root)
    normal = graph.normal()
    always = graph.node("State", "gameplay_active", TypeT="bool",
                        constants={"DefaultValue": "true"}) + ".State"
    graph.node("SetEntityContext", "normal_henry", assets={"Souls": "player"},
               constants={"Context": "kcr_normal_henry"}, edges={"IsActive": normal})
    # Retail Lua reads timed effects through entity contexts.
    context_tags = {"mentorship": 31}
    context_tags.update({f"mentor_bit_{bit}": 39 + bit for bit in range(6)})
    for name, tag in context_tags.items():
        array = graph.node("MakeArray", name + "_context_tags", TypeT=RPG + "::BuffDefinitionAITags",
                           constants={"A": tag})
        trigger = graph.node("BuffTagTrigger", name + "_context_trigger", assets={"Souls": "player"},
                             edges={"BuffTags": array + ".Array", "IsActive": always})
        state = graph.node("State", name + "_context_active", TypeT="bool",
                           edges={"SetTrue": trigger + ".OnAdded", "SetFalse": trigger + ".OnRemoved"})
        graph.node("SetEntityContext", name + "_context", assets={"Souls": "player"},
                   constants={"Context": "kcr_" + name}, edges={"IsActive": state + ".State"})

    tags = graph.node("MakeArray", "sleep_tags", TypeT=RPG + "::BuffDefinitionAITags",
                      constants={"A": 24})
    sleep = graph.node("BuffTagTrigger", "sleep", assets={"Souls": "player"},
                       edges={"BuffTags": tags + ".Array", "IsActive": normal})
    exceptional = graph.tag("exceptional_bed", 26, sleep + ".OnAdded")
    high = graph.tag("high_bed", 25, exceptional + ".False")
    for name, check, timer in (("exceptional", exceptional, 5), ("high", high, 4)):
        graph.add_buff("session_" + name, buff(3), check + ".True")
        graph.add_buff("timer_" + name, buff(timer), check + ".True")
    session = graph.tag("rest_session", 27, sleep + ".OnRemoved")
    timer = graph.tag("rest_timer", 28, session + ".True")
    graph.add_buff("well_rested", RESTED, timer + ".False")
    for branch in ("True", "False"):
        for number in (3, 4, 5):
            graph.remove_buff(f"rest_cleanup_{branch.lower()}_{number}", buff(number), timer + "." + branch)


def dialogue_option(dialog, name, prompt, key, availability):
    ports = dialog.find("Ports")
    for port, direction, kind in ((name + "_available", "In", "bool"),
                                  (name + "_purchase", "Out", "trigger")):
        ET.SubElement(ports, "Port", Name=port, Direction=direction, Type=kind)
    sequences = dialog.find("./Dialogue/Decision/Sequences")
    condition = (f"Port('{name}_available') AND ({availability}) AND "
                 f"GetActorMoney()[0] >= Port('Payment_{name}')")
    sequence = ET.SubElement(sequences, "Sequence", Name=name, Type="Payment",
                             EndType="EndDialogue", GrayOutIfSequencesUsed="Never",
                             EntryCondition=condition)
    ET.SubElement(sequence, "UiPrompt", StringName=key, Text=prompt)
    ET.SubElement(ET.SubElement(sequence, "Triggers"), "Port", Name=name + "_purchase")
    elements = ET.SubElement(sequence, "Elements")
    roles = {s.get("Role") for s in dialog.findall("./Dialogue/SelectedSouls/SelectedSoul")}
    player_role = "HENRY" if "HENRY" in roles else "HRAC"
    if player_role not in roles:
        raise ValueError(f"Missing Henry's role in {dialog.get('Name')}")
    ET.SubElement(elements, "Response", Role=player_role)


def purchase(graph, instance, role, prefix, price, availability, sequence_name):
    edge(instance, availability, sequence_name + "_available")
    edge(instance, price, "Payment_" + sequence_name)
    recipient = instance.get("Name") + "." + role
    payment = graph.node("payment", prefix + "_payment", Namespace="utils.speech",
                         edges={"moneysettings": price, "recipient": recipient})
    allowed = graph.boolean(prefix + "_allowed", "And", A=availability,
                            B=payment + ".playerhasmoney")
    check = graph.condition(prefix + "_can_pay", allowed, instance.get("Name") + "." + sequence_name + "_purchase")
    order = graph.node("TriggerSequence", prefix + "_purchase_order", edges={"Exec": check + ".True"})
    edge(graph.nodes.find(f"./payment[@Name='{payment}']"), order + ".A", "pay")
    return order + ".B"


def teacher_price(graph):
    # Use the four permanent attribute levels as a progression measure.
    # Their rounded average tracks Main Level without depending on a UI-only stat.
    values = []
    for stat in ("strength", "agility", "vitality", "speech"):
        level = graph.function("level_" + stat, "GetStatLevel", SOUL, kind="MemberFunction",
                               constants={"Stat": stat}, assets={"Soul": "player"}) + ".Value"
        values.append(level)
    first = graph.float_math("first_pair", "AddFloat", values[0], values[1])
    second = graph.float_math("second_pair", "AddFloat", values[2], values[3])
    total = graph.float_math("stat_total", "AddFloat", first, second)
    average = graph.float_math("attribute_average", "MultiplyFloat", total, 0.25)
    level = graph.function("level", "Round", MATH, edges={"Number": average}) + ".float"
    return graph.float_math("mentorship_price", "AddFloat", 15,
                            graph.float_math("mentorship_level_cost", "MultiplyFloat", level, 3))


def teacher_profile(graph, name, source, profiles):
    # NPCs carry six hidden flags encoding the installed teacher's profile.
    # The selection and buff application happen synchronously in the purchase graph.
    total = None
    bits = []
    for bit in range(6):
        present = graph.tag(f"{name}_profile_bit_{bit}", 39 + bit, soul=source)
        bits.append(present)
        value = graph.convert(f"{name}_profile_float_{bit}", present)
        if bit:
            value = graph.float_math(f"{name}_profile_weight_{bit}", "MultiplyFloat", value, 2 ** bit)
        total = value if total is None else graph.float_math(
            f"{name}_profile_sum_{bit}", "AddFloat", total, value)
    valid = graph.compare(name + "_profile_valid", total, "Greater", 0)
    in_range = graph.compare(name + "_profile_range", total, "LessEquals", len(profiles))
    valid = graph.boolean(name + "_profile_exists", "And", A=valid, B=in_range)
    index = graph.function(name + "_profile_index", "ToInt(float)", "math::conversion",
                           edges={"float": total}) + ".int"
    constants = {f"{number}Value1": guid for number, guid in profiles.items()}
    constants["DefaultValue1"] = next(iter(profiles.values()))
    selected = graph.node("Switch", name + "_profile_buff", TypeT="int",
                          ValueTypes=RPG + "::BuffGUID",
                          SwitchValues=" ".join(map(str, profiles)), constants=constants,
                          edges={"Switch": index})
    return valid, selected + ".Value1", bits


def teachers(scripts, output, profiles):
    paths = [name for name in scripts.namelist()
             if name.startswith(BASE + "skill_teachers/") and name.endswith(".xml")]
    dialogs = {}
    parents = {}
    for path in paths:
        root = ET.fromstring(scripts.read(path))
        dialog = root.find(".//FaderDialog")
        if dialog is not None and (dialog.get("Name", "").startswith("special_")
                                   or dialog.get("Name") in {"muz_nauc_me", "zena_nauc_me"}):
            dialogs[dialog.get("Name")] = (path, root, dialog)
        elif root.find(".//Nodes") is not None:
            parents[path] = root
    main_path = BASE + "skill_teachers.xml"
    parents[main_path] = ET.fromstring(scripts.read(main_path))
    patched = set()
    for path, root in parents.items():
        nodes = root.find(".//Nodes")
        instances = [node for node in nodes if node.tag in dialogs]
        if not instances:
            continue
        graph = Graph(root)
        normal = graph.normal()
        active = graph.tag("mentorship_active", 31)
        available = graph.boolean("mentorship_available", "And", A=normal,
                                  B=graph.boolean("mentorship_inactive", "Not", Value=active))
        price = teacher_price(graph)
        for instance in instances:
            name = instance.get("Name")
            source = next((e.get("From") for e in nodes.iter("Edge")
                           if e.get("To") == "teacher" and e.get("From", "").startswith(name + ".")), None)
            if source is None:
                continue
            role = source.split(".", 1)[1]
            _, _, dialog = dialogs[instance.tag]
            profile_valid, profile_buff, profile_bits = teacher_profile(graph, name, source, profiles)
            teacher_available = graph.boolean("available_" + name, "And", A=available, B=profile_valid)
            known = graph.tag("known_" + name, 38, soul=source)
            edge(instance, known, "kcr_known_mentor")
            if instance.tag not in patched:
                sequences = dialog.findall("./Dialogue/Decision/Sequences/Sequence")
                # Preserve native quest and lesson availability conditions.
                conditions = []
                for sequence in sequences:
                    condition = sequence.get("EntryCondition", "true").replace(
                        "ThisSequenceUsed()", f"SequenceUsed('{sequence.get('Name')}')")
                    # A teacher who has already trained Henry can offer guidance
                    # again after all of their ordinary lessons have been bought.
                    condition = re.sub(r"Port\('level_[^']+'\)\s*>\s*0",
                                       r"(\g<0> OR Port('kcr_known_mentor'))", condition)
                    conditions.append(condition)
                ET.SubElement(dialog.find("Ports"), "Port", Name="kcr_known_mentor",
                              Direction="In", Type="bool")
                availability = " OR ".join(f"({c})" for c in conditions)
                ports = {port.get("Name") for port in dialog.findall("./Ports/Port")}
                for port in ("je_noc", "je_zastaveny_cas"):
                    if port in ports:
                        availability = f"({availability}) AND !Port('{port}')"
                dialogue_option(dialog, "kcr_mentorship", "Ask for guidance", "ui_kcr_mentorship",
                                availability)
                patched.add(instance.tag)
            trigger = purchase(graph, instance, role, name, price, teacher_available, "kcr_mentorship")
            graph.function("mentor_" + name, "AddBuff", assets={"Souls": "player"},
                           edges={"Buff": profile_buff, "Exec": trigger})
            for bit, present in enumerate(profile_bits):
                check = graph.condition(f"{name}_apply_mentor_bit_{bit}", present, trigger)
                graph.add_buff(f"{name}_mentor_bit_{bit}", buff(30 + bit), check + ".True")
            remember = graph.function("remember_" + name, "AddBuff", constants={"Buff": buff(20)},
                                      edges={"Souls": source, "Exec": trigger})
            remember_node = graph.nodes.find(f"./Function[@Name='{remember}']")
            # Ordinary successful lesson purchases establish the same relationship.
            for lesson in nodes.findall("learnskillfromteacher"):
                if lesson.find(f"./Edge[@To='teacher'][@From='{source}']") is None:
                    continue
                for lesson_edge in lesson.findall("./Edge[@To='exec']"):
                    check = graph.condition(f"remember_{name}_{lesson.get('Name')}", normal,
                                            lesson_edge.get("From"))
                    edge(remember_node, check + ".True", "Exec")
        write_xml(root, output / path)
    for name in patched:
        path, root, _ = dialogs[name]
        write_xml(root, output / path)
    print(f"Mentorship: {len(patched)} training dialogues")
    if not {"muz_nauc_me", "zena_nauc_me"}.issubset(patched):
        raise ValueError("Missing normal skill teachers")


def mentorship_data(game, tables, source, output, buff_source, localization_output):
    # SharedSoulGuid is the RPG database's soul_id. In the installed levels,
    # the live NPC names match their soul_name (including female actors).
    teachers = read_table(tables, "rpg/skill_teacher")
    skills_by_teacher = {
        teacher.get("SharedSoulGuid"): tuple(sorted({lesson.get("Skill") for lesson in teacher.findall("Lesson")}))
        for teacher in teachers[0]
    }
    profiles = sorted(set(skills_by_teacher.values()))
    if not profiles or len(profiles) >= 64 or any(not skills for skills in profiles):
        raise ValueError("Invalid mentorship skill profiles")
    numbers = {skills: index for index, skills in enumerate(profiles, 1)}
    names = {}
    matched = set()
    for path in tables.namelist():
        if not path.startswith("Libs/Tables/rpg/soul__") or not path.endswith(".xml"):
            continue
        root = ET.fromstring(tables.read(path))
        for soul in root[0]:
            guid = soul.get("soul_id")
            if guid not in skills_by_teacher:
                continue
            name = soul.get("soul_name").lower()
            number = numbers[skills_by_teacher[guid]]
            if name in names and names[name] != number:
                raise ValueError(f"Conflicting mentor profiles for {name}")
            names[name] = number
            matched.add(guid)
    if matched != set(skills_by_teacher):
        raise ValueError(f"Missing mentorship souls: {set(skills_by_teacher) - matched}")

    root = ET.parse(buff_source).getroot()
    rows = root.find("buffs")
    guids = {}
    lua = ["-- Generated from the installed skill teacher database.", "local mentorProfiles = {"]
    for skills, number in numbers.items():
        # Keep the original UUID seed so existing mentorship effects retain their identity.
        guid = str(uuid.uuid5(uuid.NAMESPACE_URL, "kingdom_come_refined/mentorship/" + "+".join(skills)))
        guids[number] = guid
        native = [MENTOR_XP_MULTIPLIERS[skill] + "*1.05" for skill in skills if skill in MENTOR_XP_MULTIPLIERS]
        tracked = [skill for skill in skills if skill not in MENTOR_XP_MULTIPLIERS]
        row = ET.SubElement(rows, "buff", {
            "buff_id": guid, "buff_ai_tag_id": "31", "buff_name": f"kcr_mentorship_{number:02d}",
            "buff_ui_name": "kcr_mentorship_name", "buff_desc": f"kcr_mentorship_desc_{number:02d}",
            "buff_class_id": "15", "buff_exclusivity_id": "1", "buff_lifetime_id": "1",
            "buff_ui_type_id": "1", "buff_ui_visibility_id": "3", "icon_id": "perk_discoverer",
            "duration": "86400", "implementation": "Cpp:WorldTimeTimed", "is_persistent": "true",
        })
        if native:
            row.set("buff_params", ",".join(native))
        skills_lua = ", ".join(f'"{skill}"' for skill in tracked)
        lua.append(f"    [{number}] = {{ {skills_lua} }},")
    lua.extend(["}", "local mentorByName = {"])
    for name, number in sorted(names.items()):
        lua.append(f'    ["{name}"] = {number},')
    lua.append("}")
    write_xml(root, patch_path(output, "rpg/buff"))
    lua_path = output / "Scripts/Mods/kcr_services.lua"
    lua_path.parent.mkdir(parents=True, exist_ok=True)
    lua_path.write_text("\n".join(lua) + "\n" +
                        (source / "Scripts/Mods/kcr_services.lua").read_text(encoding="utf-8"),
                        encoding="utf-8")

    skill_rows = read_table(tables, "rpg/skill")[0]
    name_keys = {row.get("skill_name"): row.get("ui_string_name") for row in skill_rows}
    for language in LANGUAGES:
        with ZipFile(game / "Localization" / f"{language}_xml.pak") as archive:
            ui = ET.fromstring(archive.read("text_ui_soul.xml"))
        translated = {row[0].text: row[2].text for row in ui if len(row) >= 3}
        source_loc = ET.parse(source / f"{language}.xml").getroot()
        template = next(row[2].text for row in source_loc if row[0].text == "kcr_mentorship_desc")
        text = ET.Element("Table")
        for skills, number in numbers.items():
            skill_names = ", ".join(translated[name_keys[skill]] for skill in skills)
            add_text(text, f"kcr_mentorship_desc_{number:02d}", f"{template} ({skill_names})")
        write_xml(text, localization_output / f"{language}.xml")
    print(f"Mentorship: {len(names)} teacher records, {len(profiles)} skill profiles")
    return guids


METAL_ARMOR = {"ArmBrigandine", "ArmPlate", "Brigandine", "CoifMail", "CollarMail",
               "Cuirass", "Gauntlets", "LegsBrigandine", "LegsChain", "LegsPlate",
               "MailLong", "MailShort"}
HORSE_ARMOR = {"Bridle", "Caparison", "HorsePadded", "HorsePlate", "HorseShoe", "Saddle", "Spurs"}
FOOTWEAR = {"BootsAnkle", "BootsKnee", "Shoes", "F_Shoes"}
JEWELRY = {"Ring", "Necklace", "Spectacles"}


def category(pattern):
    parts = pattern.split(".")
    family, kind = parts[:2]
    if family == "weapon":
        return "ranged" if kind in {"bow", "crossbow_heavy", "crossbow_light",
                                   "crossbow_medium", "rifle"} else "weapon"
    if family == "ammo":
        return "ranged"
    if family == "helmet":
        return "metal"
    if family == "armor" and kind not in JEWELRY | {"*"}:
        if kind in METAL_ARMOR:
            return "metal"
        if kind in HORSE_ARMOR:
            return "horse"
        if kind in FOOTWEAR:
            return "footwear"
        return "cloth"
    if pattern.startswith("crafting_material.herb."):
        return "herb"
    if family == "poison" or pattern.startswith("food.potion."):
        return "alchemy"
    if pattern.startswith(("food.meat.", "food.bowel.", "misc.skin.",
                           "crafting_material.special.", "crafting_material.blacksmithing.craftingSkin")):
        return "hunting"
    return None


def specialist(name, group):
    profiles = {
        "weapon": ("blacksmith", "weaponsmith", "swordsmith"),
        "ranged": ("bowmaker", "bowyer", "gunsmith", "huntsman", "weaponsmith", "shootmaster"),
        "metal": ("blacksmith", "armorer", "armoursmith", "smelter"),
        "horse": ("saddler", "horsetrader", "horseblacksmith"),
        "footwear": ("shoemaker", "cobbler"),
        "cloth": ("tailor",),
        "herb": ("apothecary", "herbalist"),
        "alchemy": ("apothecary", "herbalist"),
        "hunting": ("huntsman", "butcher", "tanner"),
    }
    return any(profile in name.lower() for profile in profiles[group])


def set_shop_prices(rule, name, group):
    preferred = specialist(name, group)
    if group == "herb":
        rule.set("price_sell_multiplier", "2" if preferred else "1.6667")
        if float(rule.get("price_buy_multiplier")) < 2.5:
            rule.set("price_buy_multiplier", "2.5")
    else:
        rule.set("price_sell_multiplier", "0.48" if preferred else "0.4")


def shop_tables(tables, output):
    root = read_table(tables, "shop/shop")
    shops = root.find("Shops")
    patterns = sorted({rule.get("filter") for shop in shops for rule in shop
                       if rule.tag == "ShopItemFilter" and category(rule.get("filter"))
                       and rule.get("filter") not in {"weapon.*.*", "helmet.*.*", "ammo.*.*"}})
    patch = ET.Element(root.tag, root.attrib)
    rows = ET.SubElement(patch, shops.tag, shops.attrib)
    for shop in shops:
        name = shop.get("shop_name")
        if name.startswith(("pocestny_mistakenNPC", "prepadeniNaCeste", "shop_prepadeniVlasskehoDvora",
                            "shop_zakopanyZitrek", "shop_poi_podMostem")):
            continue
        existing = {rule.get("filter"): rule for rule in shop if rule.tag == "ShopItemFilter"}
        before = ET.tostring(shop)
        for rule in shop.findall("ShopItemFilter"):
            pattern = rule.get("filter")
            group = category(pattern)
            if group and rule.get("price_sell_multiplier") is not None:
                set_shop_prices(rule, name, group)
        # Reuse each shop's own acceptance and purchase-price filters.
        # A specific rule overrides an existing accepted wildcard.
        for pattern in patterns:
            if pattern in existing:
                continue
            family, kind = pattern.split(".")[:2]
            candidates = (f"{family}.{kind}.*", f"{family}.*.*", "player_item.*.*")
            inherit = next((existing[c] for c in candidates if c in existing), None)
            if inherit is None or inherit.get("price_sell_multiplier") is None or inherit.get("exclude") == "true":
                continue
            clone = ET.SubElement(shop, "ShopItemFilter", inherit.attrib.copy())
            clone.set("filter", pattern)
            set_shop_prices(clone, name, category(pattern))
        if ET.tostring(shop) != before:
            rows.append(shop)
    write_xml(patch, patch_path(output, "shop/shop"))
    print(f"Specialist trade: {len(rows)} shop profiles")


def main():
    game, output, gameplay_source, buff_source, source, localization_output = map(Path, sys.argv[1:])
    root = ET.parse(gameplay_source).getroot()
    gameplay(root)
    with ZipFile(game / "Data/Tables.pak") as tables:
        profiles = mentorship_data(game, tables, source, output, buff_source, localization_output)
        shop_tables(tables, output)
    with ZipFile(game / "Data/Scripts.pak") as scripts:
        # Gameplay instances must be reachable from the loaded Skald project.
        # Barbora.xml already instantiates open_world in all three regions.
        # Append our nodes to that existing graph and preserve its quest wiring.
        path = BASE.rstrip("/") + ".xml"
        host = ET.fromstring(scripts.read(path))
        nodes = host.find("./Skald/Gameplay/Nodes")
        additions = root.find("./Skald/Gameplay/Nodes")
        existing = {node.get("Name") for node in nodes}
        if existing.intersection(node.get("Name") for node in additions):
            raise ValueError("KCR gameplay node conflicts with the open_world graph")
        nodes.extend(additions)
        write_xml(host, output / path)
        teachers(scripts, output, profiles)


if __name__ == "__main__":
    main()
