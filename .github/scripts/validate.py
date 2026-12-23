"""Checks the data files, the skills, the relative links and the commit guard hook."""

import json
import os
import plistlib
import re
import subprocess
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
errors: list[str] = []


def tracked(pattern: str) -> list[Path]:
    output = subprocess.check_output(["git", "ls-files", "-z", pattern], cwd=ROOT)
    return [ROOT / name for name in output.decode("utf-8").split("\0") if name]


def read(path: Path) -> str:
    return path.read_text(encoding="utf-8-sig")


def check_data_files() -> None:
    parsers = {
        "*.json": lambda path: json.loads(
            # VS Code accepts whole-line comments in these files.
            re.sub(r"(?m)^\s*//.*$", "", read(path))
        ),
        "*.plist": lambda path: plistlib.loads(path.read_bytes()),
        "*.xml": lambda path: ET.parse(path),
    }
    for pattern, parse in parsers.items():
        for path in tracked(pattern):
            try:
                parse(path)
            except Exception as error:
                errors.append(f"{path.relative_to(ROOT)}: {error}")


def check_skills() -> None:
    for folder in sorted((ROOT / "skills").iterdir()):
        skill = folder / "SKILL.md"
        if not skill.is_file():
            errors.append(f"skills/{folder.name}: no SKILL.md")
            continue
        header = re.match(r"---\n(.*?)\n---\n", read(skill), re.S)
        if not header or f"name: {folder.name}\n" not in header[1] + "\n":
            errors.append(f"skills/{folder.name}: the name in SKILL.md does not match the folder")
        elif "description:" not in header[1]:
            errors.append(f"skills/{folder.name}: no description in SKILL.md")


def check_links() -> None:
    for path in tracked("*.md"):
        # Code blocks hold examples and templates, not real links.
        text = re.sub(r"(?ms)^\s*```.*?^\s*```", "", read(path))
        text = re.sub(r"`[^`\n]*`", "", text)
        for target in re.findall(r"\]\(([^)\s]+)\)", text):
            file = target.split("#")[0]
            if not file or re.match(r"[a-z]+:|<", file):
                continue
            # Templates link to the files of the ticket folder they are copied into.
            if "templates" in path.parts:
                continue
            if not (path.parent / file).exists():
                errors.append(f"{path.relative_to(ROOT)}: broken link {target}")


def guard_asks(script: str, command: str, env: dict[str, str]) -> bool:
    payload = json.dumps({"tool_name": "Bash", "tool_input": {"command": command}})
    result = subprocess.run(
        ["bash", script], input=payload, capture_output=True, text=True, env=env, check=False
    )
    return '"permissionDecision":"ask"' in result.stdout


def check_guard_hook() -> None:
    cases = {
        "git commit -m x": True,
        "git push": True,
        "gh pr create": True,
        "gh pr merge 1": True,
        "cd x\ngit commit -m x": True,
        "git status": False,
    }
    with tempfile.TemporaryDirectory() as folder:
        # A jq that fails, to test the fallback used when jq is not installed.
        broken_jq = Path(folder) / "jq"
        broken_jq.write_text("#!/bin/sh\nexit 127\n", newline="\n")
        broken_jq.chmod(0o755)
        without_jq = {**os.environ, "PATH": f"{folder}{os.pathsep}{os.environ['PATH']}"}

        for path in sorted((ROOT / "claude").glob("settings.*.json")):
            hooks = [
                hook["command"]
                for group in json.loads(read(path))["hooks"]["PreToolUse"]
                for hook in group["hooks"]
                if "Blocked by guard" in hook["command"]
            ]
            if not hooks:
                errors.append(f"{path.name}: the commit confirmation hook is missing")
                continue
            # Run from a file, because Windows changes backslashes in command line arguments.
            script = Path(folder) / "guard.sh"
            script.write_text(hooks[0], newline="\n")
            for command, expected in cases.items():
                for label, env in (("with jq", dict(os.environ)), ("without jq", without_jq)):
                    if guard_asks(script.as_posix(), command, env) != expected:
                        errors.append(f"{path.name}: wrong answer {label} for {command!r}")


check_data_files()
check_skills()
check_links()
check_guard_hook()
for error in errors:
    print(error)
print(f"{len(errors)} problem(s)")
raise SystemExit(bool(errors))
