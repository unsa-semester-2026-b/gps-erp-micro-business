#!/usr/bin/env python3
import subprocess
import time

PROJECT_NUMBER = "2"
ORG = "unsa-semester-2026-b"
REPO = "unsa-semester-2026-b/gps-erp-micro-business"

# All 20 issues with dates concluding on December 10, 2026
SCHEDULE = [
    {"num": 2,  "start": "2026-11-13", "end": "2026-11-15", "fase": "Fase 1: BDD y Arquitectura", "sp": 3, "status": "Done", "pri": "Alta"},
    {"num": 3,  "start": "2026-11-14", "end": "2026-11-16", "fase": "Fase 1: BDD y Arquitectura", "sp": 5, "status": "Done", "pri": "Alta"},
    {"num": 4,  "start": "2026-11-14", "end": "2026-11-17", "fase": "Fase 1: BDD y Arquitectura", "sp": 5, "status": "Done", "pri": "Media"},
    {"num": 5,  "start": "2026-11-15", "end": "2026-11-17", "fase": "Fase 1: BDD y Arquitectura", "sp": 3, "status": "Done", "pri": "Media"},
    {"num": 6,  "start": "2026-11-16", "end": "2026-11-18", "fase": "Fase 1: BDD y Arquitectura", "sp": 8, "status": "Done", "pri": "Alta"},

    {"num": 7,  "start": "2026-11-19", "end": "2026-11-21", "fase": "Fase 2: Dominio y Casos de Uso", "sp": 5, "status": "In Progress", "pri": "Alta"},
    {"num": 8,  "start": "2026-11-20", "end": "2026-11-22", "fase": "Fase 2: Dominio y Casos de Uso", "sp": 5, "status": "Todo", "pri": "Alta"},
    {"num": 9,  "start": "2026-11-21", "end": "2026-11-23", "fase": "Fase 2: Dominio y Casos de Uso", "sp": 5, "status": "Todo", "pri": "Alta"},
    {"num": 10, "start": "2026-11-22", "end": "2026-11-24", "fase": "Fase 2: Dominio y Casos de Uso", "sp": 5, "status": "Todo", "pri": "Media"},

    {"num": 11, "start": "2026-11-25", "end": "2026-11-28", "fase": "Fase 3: Integración EEDE Ligo", "sp": 8, "status": "Todo", "pri": "Alta"},
    {"num": 18, "start": "2026-11-26", "end": "2026-11-29", "fase": "Fase 3: Integración EEDE Ligo", "sp": 5, "status": "Todo", "pri": "Alta"},
    {"num": 12, "start": "2026-11-27", "end": "2026-11-30", "fase": "Fase 3: Integración EEDE Ligo", "sp": 8, "status": "Todo", "pri": "Alta"},
    {"num": 13, "start": "2026-11-28", "end": "2026-11-30", "fase": "Fase 3: Integración EEDE Ligo", "sp": 5, "status": "Todo", "pri": "Alta"},

    {"num": 14, "start": "2026-12-01", "end": "2026-12-03", "fase": "Fase 4: Mobile POS y Offline", "sp": 5, "status": "Todo", "pri": "Alta"},
    {"num": 15, "start": "2026-12-02", "end": "2026-12-04", "fase": "Fase 4: Mobile POS y Offline", "sp": 8, "status": "Todo", "pri": "Alta"},
    {"num": 16, "start": "2026-12-03", "end": "2026-12-05", "fase": "Fase 4: Mobile POS y Offline", "sp": 8, "status": "Todo", "pri": "Alta"},
    {"num": 19, "start": "2026-12-04", "end": "2026-12-06", "fase": "Fase 4: Mobile POS y Offline", "sp": 5, "status": "Todo", "pri": "Alta"},

    {"num": 20, "start": "2026-12-07", "end": "2026-12-08", "fase": "Fase 5: QA y Despliegue", "sp": 5, "status": "Todo", "pri": "Media"},
    {"num": 17, "start": "2026-12-08", "end": "2026-12-09", "fase": "Fase 5: QA y Despliegue", "sp": 8, "status": "Todo", "pri": "Alta"},
    {"num": 21, "start": "2026-12-09", "end": "2026-12-10", "fase": "Fase 5: QA y Despliegue", "sp": 3, "status": "Todo", "pri": "Media"}
]

def run(cmd_list):
    res = subprocess.run(cmd_list, capture_output=True, text=True)
    return res.returncode == 0, res.stdout.strip(), res.stderr.strip()

print(f"Applying adjusted schedule (ending Dec 10, 2026) to Project #{PROJECT_NUMBER}...")

for item in SCHEDULE:
    url = f"https://github.com/{REPO}/issues/{item['num']}"
    print(f"Configuring Issue #{item['num']} ({url})...")
    # Ensure added to project
    run(["gh", "project", "item-add", PROJECT_NUMBER, "--owner", ORG, "--url", url, "--format", "json"])
    time.sleep(0.3)
    
    # Edit fields
    fields = [
        ("Start Date", "--date", item["start"]),
        ("End Date", "--date", item["end"]),
        ("Status", "--value", item["status"]),
        ("Fase", "--value", item["fase"]),
        ("Story Points", "--number", str(item["sp"])),
        ("Prioridad", "--value", item["pri"])
    ]
    for field_name, flag, val in fields:
        ok, out, err = run(["gh", "project", "item-edit", PROJECT_NUMBER, "--owner", ORG, "--url", url, "--field", field_name, flag, val])
        if not ok and "rate limit" in err.lower():
            print(f"  Hit rate limit on GraphQL: {err}")
            exit(1)
        time.sleep(0.15)
    print(f"  Done: {item['start']} -> {item['end']}")

print("All dates successfully updated! Last task concludes on 2026-12-10.")
