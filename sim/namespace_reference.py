#!/usr/bin/env python3
"""Namespace a pre-conversion Pong RTL checkout for sim/paired_tb.sv."""
import argparse
from pathlib import Path
import re


def namespace(reference: Path, output: Path) -> None:
    if not (output / "OWNER").is_file():
        raise ValueError("output must be an existing owned work folder")
    sources = sorted((reference / "rtl").glob("*.v"))
    if not sources:
        raise ValueError("reference has no rtl/*.v files")
    names = [name for source in sources for name in re.findall(r"^module\s+(\w+)", source.read_text(), re.M)]
    if not names or len(set(names)) != len(names):
        raise ValueError("reference has missing or repeated module names")
    pattern = "|".join(map(re.escape, sorted(names, key=len, reverse=True)))
    for source in sources:
        text = source.read_text()
        text = re.sub(r"(?m)^(\s*module\s+)(" + pattern + r")(\b)",
                      lambda match: match[1] + "ref_" + match[2] + match[3], text)
        text = re.sub(r"(?m)^(\s*)(" + pattern + r")(?=\s+(?:#\s*\(|[A-Za-z_]\w*\s*\())",
                      lambda match: match[1] + "ref_" + match[2], text)
        (output / source.name).write_text(text)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--reference", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    namespace(args.reference, args.output)


if __name__ == "__main__":
    main()
