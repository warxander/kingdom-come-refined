"""Shared XML operations for KCR's build-time generators."""

import re
import xml.etree.ElementTree as ET


MOD_ID = "kingdomcomerefined"
LANGUAGES = ("English", "Russian")


def read_table(archive, part):
    raw = archive.read(f"Libs/Tables/{part}.xml")
    # Some retail tables declare ASCII but include UTF-8 Czech comments.
    return ET.fromstring(raw.replace(b'encoding="us-ascii"', b'encoding="utf-8"', 1))


def table_parts(archive, table):
    """Yield the base table and its __suffix parts in archive order."""
    pattern = re.compile(rf"Libs/Tables/({re.escape(table)}(?:__[^/]+)?)\.xml")
    for path in archive.namelist():
        if match := pattern.fullmatch(path):
            part = match[1]
            yield part, read_table(archive, part)[0]


def patch_path(output, part):
    return output / f"Libs/Tables/{part}__{MOD_ID}.xml"


def write_xml(root, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    ET.indent(root)
    ET.ElementTree(root).write(path, encoding="utf-8", xml_declaration=True)


def add_text(root, key, value):
    if not key or not value or not value.strip():
        raise ValueError(f"Empty localization key or text: {key!r}")
    row = ET.SubElement(root, "Row")
    ET.SubElement(row, "Cell").text = key
    ET.SubElement(row, "Cell")
    ET.SubElement(row, "Cell").text = value
