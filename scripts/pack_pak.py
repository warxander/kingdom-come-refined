"""Package staged files with stable metadata for both KCD2 and distribution."""

import sys
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo


def pack(destination, source, names):
    with ZipFile(destination, "w") as archive:
        for name in sorted(names):
            entry = ZipInfo(name)  # Fixed ZIP epoch, independent of checkout time.
            entry.create_system = 0  # The retail game requires the DOS creator byte.
            entry.compress_type = ZIP_DEFLATED
            entry.external_attr = 0x20
            archive.writestr(entry, (source / name).read_bytes())

    with ZipFile(destination) as archive:
        if archive.testzip() or any(item.create_system != 0 for item in archive.infolist()):
            raise ValueError(f"Invalid archive: {destination}")


if __name__ == "__main__":
    if len(sys.argv) < 4:
        sys.exit("usage: pack_pak.py <archive> <source> <path> [...]")
    pack(sys.argv[1], Path(sys.argv[2]), sys.argv[3:])
