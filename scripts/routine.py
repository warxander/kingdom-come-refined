"""Build the Routine perk, recipe data, and the two alchemy interaction hooks."""

import json
import re
import sys
import uuid
import xml.etree.ElementTree as ET
from collections import defaultdict
from pathlib import Path
from zipfile import ZipFile

from kcr_xml import LANGUAGES, MOD_ID, add_text, patch_path, read_table, table_parts, write_xml


ROUTINE_ID = str(uuid.uuid5(uuid.NAMESPACE_URL, f"{MOD_ID}/routine"))
# The quest fever tonic, gun ammunition and soap have their own crafting rules.
EXCLUDED_RECIPES = {"51", "54", "55", "56"}


def lua(value):
    if isinstance(value, str):
        return json.dumps(value, ensure_ascii=False)
    if isinstance(value, list):
        return "{" + ", ".join(lua(entry) for entry in value) + "}"
    if isinstance(value, dict):
        return "{" + ", ".join(f"[{lua(key)}] = {lua(entry)}" for key, entry in value.items()) + "}"
    if isinstance(value, (int, float)):
        return str(value)
    raise TypeError(value)


def read_localization(game, language):
    result = {}
    with ZipFile(game / "Localization" / f"{language}_xml.pak") as archive:
        for filename in ("text_ui_items.xml", "text_ui_soul.xml"):
            for row in ET.fromstring(archive.read(filename)).findall("Row"):
                if len(row) == 3:
                    result[row[0].text] = row[2].text
    return result


def add_perk(rows, perk_ids, **attributes):
    perk_id = attributes["perk_id"]
    if perk_id in perk_ids:
        raise ValueError(f"Duplicate Routine perk {perk_id}")
    perk_ids.add(perk_id)
    ET.SubElement(rows, "perk", attributes)


def build(game, output, source, localization):
    perk_path = patch_path(output, "rpg/perk")
    perks = ET.parse(perk_path).getroot()
    perk_ids = {entry.get("perk_id") for entry in perks.iter("perk")}
    labels = {}
    recipes = []
    localized = {language: read_localization(game, language) for language in LANGUAGES}
    generated = {language: ET.parse(localization / f"{language}.xml").getroot()
                 for language in LANGUAGES}

    with ZipFile(game / "Data" / "Tables.pak") as archive:
        items = {row.get("Id"): row for _, rows in table_parts(archive, "item/item")
                 for row in rows if row.get("Id")}
        known = defaultdict(list)
        for _, rows in table_parts(archive, "rpg/perk"):
            perk_ids.update(row.get("perk_id") for row in rows)
        for row in read_table(archive, "rpg/perk_recipe")[0]:
            known[row.get("recipe_id")].append(row.get("perk_id"))

        add_perk(perks[0], perk_ids, perk_id=ROUTINE_ID, perk_name="KCR: Routine",
                 perk_ui_name="kcr_routine_name", perk_ui_desc="kcr_routine_desc",
                 perk_ui_lore_desc="kcr_routine_lore", icon_id="perk_secrets_of_equilibrium_i",
                 level="10", skill_selector="6", visibility="2", autolearnable="false",
                 exclude_in_game_mode="2")

        ingredients_by_recipe = set()
        all_products = {}
        data = read_table(archive, "minigame/AlchemyRecipe")
        for row in data.iter("AlchemyRecipe"):
            recipe_id = row.get("RecipeId")
            if recipe_id in EXCLUDED_RECIPES:
                continue
            if not known[recipe_id]:
                raise ValueError(f"Routine recipe {recipe_id} has no recipe perk")
            ingredients = []
            for item in row.findall("./Ingredients/AlchemyIngredient"):
                guid = item.get("IngredientItemId")
                fresh = items[guid]
                dried = fresh.get("DriedItemId")
                ingredients.append({"guid": guid, "dried": dried or "", "count": int(item.get("Quantity"))})
                for variant in (fresh, items[dried] if dried else None):
                    if variant is None:
                        continue
                    name = variant.get("UIName")
                    aliases = {name, variant.get("Name")}
                    aliases.update(localized[lang].get(name) for lang in LANGUAGES)
                    for alias in sorted(value for value in aliases if value):
                        # Reject collisions between two different ingredients rather than guess a recipe.
                        for key in (alias.strip(), alias.strip().lower()):
                            previous = labels.setdefault(key, guid)
                            if previous != guid:
                                raise ValueError(f"Ambiguous ingredient label {key}")
            signature = "|".join(sorted(ingredient["guid"] for ingredient in ingredients))
            if signature in ingredients_by_recipe:
                raise ValueError(f"Ambiguous ingredient set for Routine recipe {recipe_id}")
            ingredients_by_recipe.add(signature)

            products = []
            for product in sorted(row.findall("./Products/AlchemyProduct"), key=lambda p: int(p.get("Quality"))):
                guid = product.get("ProductItemId")
                if guid not in items or all_products.setdefault(guid, recipe_id) != recipe_id:
                    raise ValueError(f"Ambiguous product for Routine recipe {recipe_id}")
                products.append({"guid": guid, "yield": int(product.get("MaxYield"))})
            if len(products) != 4:
                raise ValueError(f"Expected four quality tiers for recipe {recipe_id}")

            mastery = []
            for quality in range(1, 4):
                mastery_id = str(uuid.uuid5(uuid.NAMESPACE_URL, f"{MOD_ID}/routine/{recipe_id}/{quality}"))
                add_perk(perks[0], perk_ids, perk_id=mastery_id,
                         perk_name=f"KCR: Routine recipe {recipe_id} quality {quality}",
                         visibility="0", autolearnable="false", exclude_in_game_mode="2")
                mastery.append(mastery_id)

            hint = f"kcr_routine_recipe_{recipe_id}"
            for language, root in generated.items():
                title = localized[language][row.get("UIName")].strip()
                prefix = "Routine" if language == "English" else "Рутина"
                add_text(root, hint, f"{prefix} — {title}")
            recipes.append({"id": int(recipe_id), "known": known[recipe_id], "mastery": mastery,
                            "ingredients": ingredients, "signature": signature,
                            "products": products, "hint": hint, "xp": float(row.get("BaseQualityRewardXP"))})

        params = {row.get("rpg_param_key"): row.get("rpg_param_value")
                  for row in read_table(archive, "rpg/rpg_param")[0]}
        xp_multipliers = [1, float(params["AlchemyXPMultiplierSecondQualityPotion"]),
                          float(params["AlchemyXPMultiplierThirdQualityPotion"])]

    text = {
        "kcr_routine_name": ("Routine", "Рутина"),
        "kcr_routine_desc": (
            "Brew a potion by hand to learn it. To repeat the recipe, prepare it, leave the minigame and hold Use at the alchemy bench. You get up to two potions plus any Secret of Matter bonuses. Quality is capped at Strong and you earn 10% of the usual experience.",
            "Свари снадобье вручную, чтобы освоить рецепт. Для повторной варки подготовь ингредиенты, выйди из мини-игры и удерживай кнопку взаимодействия у алхимического стола. Ты получишь до двух зелий и прибавку от «Тайны материи», если она действует. Высшее доступное качество — сильное. Опыт — 10% от обычного.",
        ),
        "kcr_routine_lore": (
            "Once you've burned enough herbs, your hands will remember the recipe better than your head.",
            "Когда спалишь достаточно трав, руки запомнят рецепт лучше головы.",
        ),
        "kcr_routine_select": ("Routine — prepare a recipe", "Рутина — подготовь рецепт"),
        "kcr_routine_unmastered": ("Brew this recipe by hand first.", "Сначала приготовь это снадобье вручную."),
        "kcr_routine_ingredients": ("Not enough ingredients.", "Недостаточно ингредиентов."),
        "kcr_routine_failure": ("The potion could not be brewed.", "Приготовить снадобье не удалось."),
    }
    for index, language in enumerate(LANGUAGES):
        for key, values in text.items():
            add_text(generated[language], key, values[index])
        write_xml(generated[language], localization / f"{language}.xml")
    write_xml(perks, perk_path)

    # Keep recipe and ingredient IDs in sync with the installed game.
    header = [
        f"local routinePerk = {lua(ROUTINE_ID)}",
        f"local xpMultipliers = {lua(xp_multipliers)}",
        f"local ingredientLabels = {lua(labels)}",
        "local recipes = {",
        *(f"    {lua(recipe)}," for recipe in recipes),
        "}",
    ]
    runtime_path = "Scripts/Mods/kcr_routine.lua"
    target = output / runtime_path
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text("\n".join(header) + "\n" + (source / runtime_path).read_text(encoding="utf-8"), encoding="utf-8")

    with ZipFile(game / "Data" / "Scripts.pak") as archive:
        alchemy_table = "Scripts/Entities/WH/Minigames/AlchemyTable.lua"
        alchemy_item = "Scripts/Entities/WH/Minigames/AlchemyItem.lua"
        table = archive.read(alchemy_table).decode("utf-8").replace("\r\n", "\n")
        item = archive.read(alchemy_item).decode("utf-8").replace("\r\n", "\n")
        pattern = r"(?ms)(^function AlchemyTable:GetActions\(user, firstFast\)\n.*?)(^\treturn output\nend\b)"
        table, count = re.subn(pattern, r"\1\tif KcrRoutine then KcrRoutine.addAction(self, user, firstFast, output) end\n\2", table)
        if count != 1 or table.count("\t\t\tAlchemy.StartAlchemy(user.id, self.id)") != 1:
            raise ValueError("AlchemyTable interaction changed")
        table = table.replace("\t\t\tAlchemy.StartAlchemy(user.id, self.id)",
                              "\t\t\tif KcrRoutine then KcrRoutine.begin(self, user) end\n\t\t\tAlchemy.StartAlchemy(user.id, self.id)")
        pattern = r"(?m)(^function AlchemyItem:OnUse\(\)\n(?:[ \t]*\n)*)(\tAlchemy\.OnUse\(self\.nUserId\))"
        item, count = re.subn(pattern, r"\1\tif KcrRoutine then KcrRoutine.manualAction(self) end\n\2", item)
        if count != 1:
            raise ValueError("AlchemyItem interaction changed")
        for path, content in ((alchemy_table, table), (alchemy_item, item)):
            target = output / path
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(content, encoding="utf-8")
    print(f"Routine: {len(recipes)} recipes; one learnable perk and {len(recipes) * 3} persistent mastery records.")


if __name__ == "__main__":
    build(*map(Path, sys.argv[1:]))
