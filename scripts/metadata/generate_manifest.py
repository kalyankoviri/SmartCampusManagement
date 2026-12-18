from pathlib import Path
import xml.etree.ElementTree as ET

ROOT = Path("force-app/main/default")
MANIFEST = Path("manifest/package.xml")
NS = "http://soap.sforce.com/2006/04/metadata"

package = ET.Element("Package", xmlns=NS)

metadata_dirs = {
    "CustomObject": ("objects", ".object-meta.xml"),
    "ApexClass": ("classes", ".cls"),
    "ApexTrigger": ("triggers", ".trigger"),
    "PermissionSet": ("permissionsets", ".permissionset-meta.xml"),
    "Flow": ("flows", ".flow-meta.xml"),
}

for metadata_type, (folder, suffix) in metadata_dirs.items():
    directory = ROOT / folder

    if not directory.exists():
        continue

    members = sorted(
        file.name[:-len(suffix)]
        for file in directory.rglob(f"*{suffix}")
    )

    if members:
        types = ET.SubElement(package, f"{{{NS}}}types")

        for member in members:
            ET.SubElement(types, f"{{{NS}}}members").text = member

        ET.SubElement(types, f"{{{NS}}}name").text = metadata_type

ET.SubElement(package, f"{{{NS}}}version").text = "68.0"
ET.indent(package, space="    ")

MANIFEST.parent.mkdir(parents=True, exist_ok=True)

ET.ElementTree(package).write(
    MANIFEST,
    encoding="UTF-8",
    xml_declaration=True
)

print("Manifest generated successfully!")
print("Location:", MANIFEST)
