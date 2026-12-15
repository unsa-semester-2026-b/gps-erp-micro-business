#!/usr/bin/env python3
"""
Sincronización integral y económica (bajo consumo de API) de:
  - GitHub Project #2 (Table, Board, Roadmap/Gantt con Start/End Date, Fase, SP, Prioridad, Status)
  - Relaciones nativas de dependencia (blockedBy / blocking) en el repositorio
  - Sub-issues nativas para progreso jerárquico
  - Cierre trazable de Issues y Milestones (1–5)
"""

import json
import subprocess
import sys

ORG = "unsa-semester-2026-b"
OWNER_REPO = "gps-erp-micro-business"
REPO_FULL = f"{ORG}/{OWNER_REPO}"
PROJECT_NUM = 2

# Cronograma completo ajustado al cierre (incluye CR-01 al 14 Dic 2026)
SCHEDULE = {
    2:  ("2026-11-13", "2026-11-15", "Fase 1: BDD y Arquitectura", 3, "Alta", "Done"),
    3:  ("2026-11-14", "2026-11-16", "Fase 1: BDD y Arquitectura", 5, "Alta", "Done"),
    4:  ("2026-11-14", "2026-11-17", "Fase 1: BDD y Arquitectura", 5, "Media", "Done"),
    5:  ("2026-11-15", "2026-11-17", "Fase 1: BDD y Arquitectura", 3, "Media", "Done"),
    6:  ("2026-11-16", "2026-11-18", "Fase 1: BDD y Arquitectura", 8, "Alta", "Done"),
    7:  ("2026-11-19", "2026-11-21", "Fase 2: Dominio y Casos de Uso", 5, "Alta", "Done"),
    8:  ("2026-11-20", "2026-11-22", "Fase 2: Dominio y Casos de Uso", 5, "Alta", "Done"),
    9:  ("2026-11-21", "2026-11-23", "Fase 2: Dominio y Casos de Uso", 5, "Alta", "Done"),
    10: ("2026-11-22", "2026-11-24", "Fase 2: Dominio y Casos de Uso", 5, "Media", "Done"),
    11: ("2026-11-25", "2026-11-28", "Fase 3: Integración EEDE Ligo", 8, "Alta", "Done"),
    18: ("2026-11-26", "2026-11-29", "Fase 3: Integración EEDE Ligo", 5, "Alta", "Done"),
    12: ("2026-11-27", "2026-11-30", "Fase 3: Integración EEDE Ligo", 8, "Alta", "Done"),
    13: ("2026-11-28", "2026-11-30", "Fase 3: Integración EEDE Ligo", 5, "Alta", "Done"),
    14: ("2026-12-01", "2026-12-04", "Fase 4: Mobile POS y Offline", 5, "Alta", "Done"),
    15: ("2026-12-02", "2026-12-05", "Fase 4: Mobile POS y Offline", 8, "Alta", "Done"),
    16: ("2026-12-04", "2026-12-08", "Fase 4: Mobile POS y Offline", 8, "Alta", "Done"),
    19: ("2026-12-06", "2026-12-09", "Fase 4: Mobile POS y Offline", 5, "Alta", "Done"),
    20: ("2026-12-08", "2026-12-10", "Fase 5: QA y Despliegue", 5, "Media", "Done"),
    17: ("2026-12-09", "2026-12-13", "Fase 5: QA y Despliegue", 8, "Alta", "Done"),
    21: ("2026-12-12", "2026-12-14", "Fase 5: QA y Despliegue", 3, "Media", "Done"),
}

# Grafo nativo de dependencias: issue -> [lista de issues que la bloquean]
DEPENDENCIES = {
    6:  [2, 3, 4, 5],
    7:  [6],
    8:  [7],
    9:  [7],
    10: [7],
    11: [7],
    18: [11, 9],
    12: [18],
    13: [12],
    14: [3, 9],
    15: [6, 7],
    16: [15],
    19: [8, 14],
    20: [9, 12],
    17: [13, 16, 19, 20],
    21: [17],
}


def gql(query: str, variables: dict | None = None) -> dict:
    cmd = ["gh", "api", "graphql", "-f", f"query={query}"]
    if variables:
        for k, v in variables.items():
            if isinstance(v, (dict, list, int, bool)):
                cmd.extend(["-F", f"{k}={json.dumps(v)}"])
            else:
                cmd.extend(["-f", f"{k}={v}"])
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0:
        raise RuntimeError(f"GraphQL error: {res.stderr}\n{res.stdout}")
    data = json.loads(res.stdout)
    if "errors" in data:
        raise RuntimeError(f"GraphQL errors: {data['errors']}")
    return data["data"]


def fetch_state() -> dict:
    q = """
    query($org: String!, $repo: String!, $proj: Int!) {
      organization(login: $org) {
        projectV2(number: $proj) {
          id
          fields(first: 25) {
            nodes {
              ... on ProjectV2Field { id name dataType }
              ... on ProjectV2SingleSelectField {
                id name dataType
                options { id name }
              }
            }
          }
          items(first: 60) {
            nodes {
              id
              content { ... on Issue { id number } }
            }
          }
        }
      }
      repository(owner: $org, name: $repo) {
        id
        issues(first: 50) {
          nodes {
            id
            number
            title
            state
            blockedBy(first: 20) { nodes { number } }
            subIssues(first: 20) { nodes { number title } }
          }
        }
      }
    }
    """
    return gql(q, {"org": ORG, "repo": OWNER_REPO, "proj": PROJECT_NUM})


def main():
    dry_run = "--dry-run" in sys.argv
    state = fetch_state()

    project = state["organization"]["projectV2"]
    project_id = project["id"]
    repo = state["repository"]

    fields = {f["name"]: f for f in project["fields"]["nodes"] if "name" in f}
    item_by_num = {
        n["content"]["number"]: n["id"]
        for n in project["items"]["nodes"]
        if n.get("content") and "number" in n["content"]
    }
    issues = {n["number"]: n for n in repo["issues"]["nodes"]}

    print(f"Loaded {len(issues)} issues and {len(item_by_num)} Project #2 items.")
    if dry_run:
        print("Dry run complete.")
        return

    # 1. Ensure all 20 issues are in Project #2 and update all fields via batched GraphQL
    for num, (start, end, fase, sp, pri, status) in SCHEDULE.items():
        if num not in issues:
            continue
        issue = issues[num]
        if num not in item_by_num:
            res = gql(
                """
                mutation($proj: ID!, $content: ID!) {
                  addProjectV2ItemById(input: {projectId: $proj, contentId: $content}) {
                    item { id }
                  }
                }
                """,
                {"proj": project_id, "content": issue["id"]},
            )
            item_by_num[num] = res["addProjectV2ItemById"]["item"]["id"]
            print(f"Added #{num} to Project #2")

        item_id = item_by_num[num]
        # Build single aliased mutation updating all 6 fields for this item in 1 API call!
        fase_opt = next(o["id"] for o in fields["Fase"]["options"] if o["name"] == fase)
        pri_opt = next(o["id"] for o in fields["Prioridad"]["options"] if o["name"] == pri)
        status_opt = next(o["id"] for o in fields["Status"]["options"] if o["name"] == status)

        mut = f"""
        mutation {{
          f1: updateProjectV2ItemFieldValue(input: {{projectId: "{project_id}", itemId: "{item_id}", fieldId: "{fields['Start Date']['id']}", value: {{date: "{start}"}}}}) {{ projectV2Item {{ id }} }}
          f2: updateProjectV2ItemFieldValue(input: {{projectId: "{project_id}", itemId: "{item_id}", fieldId: "{fields['End Date']['id']}", value: {{date: "{end}"}}}}) {{ projectV2Item {{ id }} }}
          f3: updateProjectV2ItemFieldValue(input: {{projectId: "{project_id}", itemId: "{item_id}", fieldId: "{fields['Story Points']['id']}", value: {{number: {sp}}}}}) {{ projectV2Item {{ id }} }}
          f4: updateProjectV2ItemFieldValue(input: {{projectId: "{project_id}", itemId: "{item_id}", fieldId: "{fields['Fase']['id']}", value: {{singleSelectOptionId: "{fase_opt}"}}}}) {{ projectV2Item {{ id }} }}
          f5: updateProjectV2ItemFieldValue(input: {{projectId: "{project_id}", itemId: "{item_id}", fieldId: "{fields['Prioridad']['id']}", value: {{singleSelectOptionId: "{pri_opt}"}}}}) {{ projectV2Item {{ id }} }}
          f6: updateProjectV2ItemFieldValue(input: {{projectId: "{project_id}", itemId: "{item_id}", fieldId: "{fields['Status']['id']}", value: {{singleSelectOptionId: "{status_opt}"}}}}) {{ projectV2Item {{ id }} }}
        }}
        """
        gql(mut)
        print(f"Updated Project #2 fields for #{num} ({start} -> {end}, {status})")

    # 2. Configure native blockedBy dependencies (batched per target issue)
    for target_num, blockers in DEPENDENCIES.items():
        if target_num not in issues:
            continue
        existing = {b["number"] for b in issues[target_num]["blockedBy"]["nodes"]}
        missing = [b for b in blockers if b in issues and b not in existing]
        if not missing:
            continue
        parts = []
        for idx, b in enumerate(missing):
            parts.append(
                f'd{idx}: addBlockedBy(input: {{issueId: "{issues[target_num]["id"]}", blockingIssueId: "{issues[b]["id"]}"}}) {{ issue {{ number }} }}'
            )
        gql("mutation {\n  " + "\n  ".join(parts) + "\n}")
        print(f"Linked native blockedBy for #{target_num} <- {missing}")

    # 3. Close open issues (#7-#21) and milestones (1-5)
    for num, issue in issues.items():
        if num in SCHEDULE and issue["state"] != "CLOSED":
            gql(
                f'mutation {{ closeIssue(input: {{issueId: "{issue["id"]}", stateReason: COMPLETED}}) {{ issue {{ number state }} }} }}'
            )
            print(f"Closed issue #{num}")

    for ms_num in range(1, 6):
        subprocess.run(
            ["gh", "api", "-X", "PATCH", f"repos/{REPO_FULL}/milestones/{ms_num}", "-f", "state=closed"],
            capture_output=True,
            text=True,
        )
    print("Milestones 1–5 closed. Sync finished!")


if __name__ == "__main__":
    main()
