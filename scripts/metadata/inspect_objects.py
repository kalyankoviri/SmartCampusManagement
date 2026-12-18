import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path("force-app/main/default/objects")
OUTPUT = Path("metadata/phase4-apex/object_inventory.txt")

NS = {"sf": "http://soap.sforce.com/2006/04/metadata"}

completed = {
    "Student__c",
    "Faculty__c",
    "Course__c",
    "Course_Subject__c",
    "Class_Schedule__c"
}

lines = []

for obj_dir in sorted(ROOT.iterdir()):
    if not obj_dir.is_dir():
        continue

    obj = obj_dir.name

    if obj in completed:
        continue

    lines.append(f"\n{'=' * 75}")
    lines.append(f"OBJECT: {obj}")
    lines.append("=" * 75)

    fields_dir = obj_dir / "fields"

    if not fields_dir.exists():
        lines.append("No field metadata found.")
        continue

    for file in sorted(fields_dir.glob("*.field-meta.xml")):
        try:
            root = ET.parse(file).getroot()

            def get(tag):
                node = root.find(f"sf:{tag}", NS)
                return node.text.strip() if node is not None and node.text else "-"

            lines.append(
                f"\nField: {get('fullName')}"
                f"\nLabel: {get('label')}"
                f"\nType: {get('type')}"
                f"\nRequired: {get('required')}"
                f"\nReferenceTo: {get('referenceTo')}"
                f"\nRelationshipName: {get('relationshipName')}"
                f"\nFormula: {get('formula')}"
            )

            values = root.findall(
                ".//sf:valueSet/sf:valueSetDefinition/sf:value/sf:fullName",
                NS
            )

            if values:
                lines.append(
                    "Picklist Values: " +
                    ", ".join(v.text for v in values if v.text)
                )

        except Exception as error:
            lines.append(f"ERROR reading {file}: {error}")

OUTPUT.parent.mkdir(parents=True, exist_ok=True)
OUTPUT.write_text("\n".join(lines), encoding="utf-8")

print("\nInventory generated successfully!")
print(f"Output: {OUTPUT}")
print(f"Remaining objects inspected: {len(list(ROOT.iterdir())) - len(completed)}")
print(f"Fields inspected: {sum(1 for x in lines if x.startswith('Field: '))}")
