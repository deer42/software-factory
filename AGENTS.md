# Software Factory

- `runner/main.ts` steuert Issues, Job-Container und den Board-Status. Die Runner-Tests laufen mit `node --test runner/main.test.ts`.
- `image/` enthält das Job-Image und die Startskripte für Codex und Claude Code. Änderungen am Container lassen sich mit `docker build -f image/Dockerfile .` prüfen.
- `playbooks/factory.md` beschreibt die Phasen und Pflicht-Checks für Jobs. `workflows/starter-kit/` enthält die Workflow-Skills, Vorlagen und Stack-Packs. Die lokal installierbaren Vorbereitungsskills liegen unter `local-skills/`.
- Die Befehle zum Installieren, Prüfen und Starten eines Zielprojekts stehen in dessen `.factory/setup.json`. Dessen `docs/stack.md` bestimmt die Stack-Packs.
