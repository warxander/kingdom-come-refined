"""Add the configured quest perk rewards to the game's native quest graphs."""

import json
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from zipfile import ZipFile

from kcr_xml import write_xml


BASE = "Quests/Final/Barbora/"


def add_perk_rewards(root, reward):
    nodes = root.find(".//Nodes")
    if nodes is None:
        raise ValueError(f"No graph nodes for {reward['quest']}")
    triggers = reward["triggers"]
    for trigger in triggers:
        source, port = trigger.rsplit(".", 1)
        node = nodes.find(f"./*[@Name='{source}']")
        if node is None:
            raise ValueError(f"Missing reward trigger: {trigger}")
        # State.OnDone is built in. Other trigger ports must already be wired in the graph.
        is_done_state = node.tag == "State" and port == "OnDone" and node.find("./Edge[@To='SetDone']") is not None
        if not is_done_state and not any(edge.get("From") == trigger for edge in nodes.iter("Edge")):
            raise ValueError(f"Unknown reward trigger port: {trigger}")

    if "reward" in reward:
        name = reward["reward"]
        node = nodes.find(f"./AddReward[@Name='{name}']")
        if node is None:
            raise ValueError(f"Missing reward node: {name}")
        existing_triggers = [edge.get("From") for edge in node.findall("./Edge[@To='AddReward']")]
        if existing_triggers != triggers:
            raise ValueError(f"Reward triggers changed for {name}: {existing_triggers}")
        rewards = node.find("Rewards")
        if rewards is None:
            raise ValueError(f"Missing Rewards element: {name}")
    else:
        name = "kcr_quest_perks"
        if nodes.find(f"./*[@Name='{name}']") is not None:
            raise ValueError(f"Duplicate reward node: {name}")
        source = nodes.find(f"./*[@Name='{triggers[0].rsplit('.', 1)[0]}']")
        node = ET.SubElement(nodes, "AddReward", Name=name,
                             PositionX=str(int(source.get("PositionX", "0")) + 350),
                             PositionY=str(int(source.get("PositionY", "0")) + 100))
        for trigger in triggers:
            ET.SubElement(node, "Edge", From=trigger, To="AddReward")
        rewards = ET.SubElement(node, "Rewards")

    for perk in reward["perks"]:
        if any(entry.get("Perk") == perk for entry in rewards.findall("PerkReward")):
            raise ValueError(f"Duplicate quest perk: {perk}")
        ET.SubElement(rewards, "PerkReward", Perk=perk)


def main(game, output, source):
    config = json.loads((source / "quest_perks.json").read_text(encoding="utf-8"))
    with ZipFile(game / "Data/Scripts.pak") as scripts:
        for reward in config:
            path = BASE + reward["graph"]
            target = output / path
            parser = ET.XMLParser(target=ET.TreeBuilder(insert_comments=True))
            data = target.read_bytes() if target.exists() else scripts.read(path)
            root = ET.fromstring(data, parser=parser)
            add_perk_rewards(root, reward)
            write_xml(root, target)
    count = sum(len(reward["perks"]) for reward in config)
    print(f"Quest perks: {count} permanent rewards across {len(config)} quests.")


if __name__ == "__main__":
    main(*map(Path, sys.argv[1:]))
