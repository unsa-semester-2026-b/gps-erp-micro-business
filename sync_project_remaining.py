#!/usr/bin/env python3
import subprocess
import time

PROJECT_NUMBER = "2"
ORG = "unsa-semester-2026-b"
REPO = "unsa-semester-2026-b/gps-erp-micro-business"

ITEMS_TO_SYNC = [
    {
        "issue_number": 16, # MOB-03
        "url": f"https://github.com/{REPO}/issues/16",
        "start": "2026-12-28", "end": "2027-01-04",
        "status": "Todo", "fase": "Fase 4: Mobile POS y Offline", "sp": "8", "priority": "Alta"
    },
    {
        "issue_number": 17, # QA-01
        "url": f"https://github.com/{REPO}/issues/17",
        "start": "2027-01-13", "end": "2027-01-18",
        "status": "Todo", "fase": "Fase 5: QA y Despliegue", "sp": "8", "priority": "Alta"
    },
    {
        "issue_number": 18, # BAAS-02
        "url": f"https://github.com/{REPO}/issues/18",
        "start": "2026-12-09", "end": "2026-12-14",
        "status": "Todo", "fase": "Fase 3: Integración EEDE Ligo", "sp": "5", "priority": "Alta"
    },
    {
        "issue_number": 19, # MOB-04
        "url": f"https://github.com/{REPO}/issues/19",
        "start": "2027-01-02", "end": "2027-01-08",
        "status": "Todo", "fase": "Fase 4: Mobile POS y Offline", "sp": "5", "priority": "Alta"
    },
    {
        "issue_number": 20, # TAX-01
        "url": f"https://github.com/{REPO}/issues/20",
        "start": "2027-01-09", "end": "2027-01-14",
        "status": "Todo", "fase": "Fase 5: QA y Despliegue", "sp": "5", "priority": "Media"
    },
    {
        "issue_number": 21, # DOC-01
        "url": f"https://github.com/{REPO}/issues/21",
        "start": "2027-01-17", "end": "2027-01-22",
        "status": "Todo", "fase": "Fase 5: QA y Despliegue", "sp": "3", "priority": "Media"
    }
]

def run(cmd_list):
    res = subprocess.run(cmd_list, capture_output=True, text=True)
    return res.returncode == 0, res.stdout.strip(), res.stderr.strip()

print(f"Syncing {len(ITEMS_TO_SYNC)} remaining issues into Project #{PROJECT_NUMBER}...")

for item in ITEMS_TO_SYNC:
    url = item["url"]
    print(f"Syncing #{item['issue_number']}: {url}")
    # Add item
    ok, out, err = run(["gh", "project", "item-add", PROJECT_NUMBER, "--owner", ORG, "--url", url, "--format", "json"])
    time.sleep(0.5)
    
    # Edit fields
    fields = [
        ("Start Date", "--date", item["start"]),
        ("End Date", "--date", item["end"]),
        ("Status", "--value", item["status"]),
        ("Fase", "--value", item["fase"]),
        ("Story Points", "--number", item["sp"]),
        ("Prioridad", "--value", item["priority"])
    ]
    for field_name, flag, val in fields:
        run(["gh", "project", "item-edit", PROJECT_NUMBER, "--owner", ORG, "--url", url, "--field", field_name, flag, str(val)])
        time.sleep(0.2)
    print(f"  Configured: {item['start']} -> {item['end']} ({item['fase']})")

print("Finished syncing remaining items.")
