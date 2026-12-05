#!/usr/bin/env python3
"""Export the shared app and game engine as a self-contained iPad app playground."""
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = Path("Taap Taap.swiftpm")


def package_playground():
    destination = ROOT / "dist" / "Taap-Taap-iPad-mini.zip"
    destination.parent.mkdir(exist_ok=True)
    with ZipFile(destination, "w", ZIP_DEFLATED) as archive:
        archive.write(ROOT / "scripts/ipad-playground/Package.swift", PACKAGE / "Package.swift")
        for source_dir, target_dir in (
            ("TaapTaapiOS", "App"),
            ("Sources/TaapTaapCore", "Sources/TaapTaapCore"),
        ):
            source = ROOT / source_dir
            for file in sorted(source.rglob("*")):
                relative = file.relative_to(source)
                if file.is_file() and relative != Path("Resources/Info.plist") and not file.name.startswith("."):
                    archive.write(file, PACKAGE / target_dir / relative)
    print(destination)


if __name__ == "__main__":
    package_playground()
