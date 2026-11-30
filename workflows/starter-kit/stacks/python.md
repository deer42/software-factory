# Stack-Pack: Python

Gilt, wenn `docs/stack.md` unter „Stack-Packs" `python` nennt.

## Umgebung
- Python und Pakete über **uv** (im Factory-Image vorhanden). Virtuelle Umgebung im Projekt (`.venv`), nie systemweit installieren.
- Abhängigkeiten stehen in `pyproject.toml` oder `requirements*.txt`. Neue Pakete nur, wenn die Spec sie wirklich braucht, und dann mit Begründung in `design.md`.
- Die Python-Version aus `pyproject.toml` (`requires-python`) bzw. `docs/stack.md` einhalten.

## Code
- Bestehenden Stil übernehmen (Formatter/Linter aus `pyproject.toml`, z. B. ruff). Gibt es keinen, PEP 8.
- Type Hints für neue öffentliche Funktionen.
- Logik von Ein-/Ausgabe trennen (Hardware, Netzwerk, Dateisystem, UI), damit sie ohne diese testbar ist.

## Tests
- **pytest**. Tests liegen dort, wo das Projekt sie schon hat (meist `tests/`), Fixtures in `conftest.py`.
- Jedes Akzeptanzkriterium bekommt mindestens einen Test.
- Keine echten externen Dienste, Geräte oder Netzwerkzugriffe in Tests: Mocks, Fakes oder den Mock-Modus des Projekts verwenden.

## Apps ohne Web-Oberfläche (CLI, Desktop, SDL/pygame, Dienste)
- Kein Browser-Test. Geprüft wird über die Tests und, falls vorhanden, einen Mock-/Headless-Modus (z. B. `SDL_VIDEODRIVER=offscreen`).
- Hardware (Kamera, Bluetooth, GPIO, Drucker …) ist im Container nicht vorhanden. Verhalten dagegen nur über Fakes prüfen und im PR klar sagen, was auf echter Hardware noch getestet werden muss.
- In `.factory/setup.json` `"preview": false` setzen, dann startet die Factory keine Web-Vorschau.

## Befehle (Beispiel, siehe `.factory/setup.json`)
- install `uv venv -q .venv && uv pip install -q --python .venv/bin/python -r requirements.txt -r requirements-dev.txt`
- checks: `.venv/bin/python -m pytest -q`, optional `uvx ruff check .`
