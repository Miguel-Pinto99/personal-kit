"""Checks the data files, the skills, the relative links and the commit guard hook."""

import json
import os
import plistlib
import re
import subprocess
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[1]
SKILLS = sorted(path for path in (ROOT / "skills").iterdir() if path.is_dir())
SETTINGS = sorted((ROOT / "claude").glob("settings.*.json"))


def tracked(*patterns: str) -> list[Path]:
    output = subprocess.check_output(["git", "ls-files", "-z", *patterns], cwd=ROOT)
    return [ROOT / name for name in output.decode("utf-8").split("\0") if name]


def read(path: Path) -> str:
    return path.read_text(encoding="utf-8-sig")


def name(value: object) -> str:
    return (
        value.relative_to(ROOT).as_posix() if isinstance(value, Path) else repr(value)
    )


@pytest.mark.parametrize("path", tracked("*.json"), ids=name)
def test_json_is_valid(path):
    # VS Code accepts whole-line comments in these files.
    json.loads(re.sub(r"(?m)^\s*//.*$", "", read(path)))


@pytest.mark.parametrize("path", tracked("*.plist"), ids=name)
def test_plist_is_valid(path):
    assert plistlib.loads(path.read_bytes())


@pytest.mark.parametrize("folder", SKILLS, ids=name)
def test_skill_header(folder):
    header = re.match(r"---\n(.*?)\n---\n", read(folder / "SKILL.md"), re.DOTALL)
    assert header, "SKILL.md has no header"
    lines = header[1].splitlines()
    assert f"name: {folder.name}" in lines
    assert any(line.startswith("description:") for line in lines)


@pytest.mark.parametrize("folder", SKILLS, ids=name)
def test_readme_lists_the_skill(folder):
    assert f"(skills/{folder.name}/" in read(ROOT / "README.md")


# Templates link to the files of the ticket folder they are copied into.
@pytest.mark.parametrize(
    "path", [p for p in tracked("*.md") if "templates" not in p.parts], ids=name
)
def test_relative_links(path):
    # Code blocks hold examples and templates, not real links.
    text = re.sub(r"(?ms)^\s*```.*?^\s*```", "", read(path))
    text = re.sub(r"`[^`\n]*`", "", text)
    targets = [target.split("#")[0] for target in re.findall(r"\]\(([^)\s]+)\)", text)]
    files = [file for file in targets if file and not re.match(r"[a-z]+:|<", file)]
    assert [file for file in files if not (path.parent / file).exists()] == []


@pytest.fixture(params=["with jq", "without jq"])
def environment(request, tmp_path):
    if request.param == "with jq":
        return dict(os.environ)
    # A jq that fails, to test the fallback used when jq is not installed.
    broken_jq = tmp_path / "jq"
    broken_jq.write_text("#!/bin/sh\nexit 127\n", newline="\n")
    broken_jq.chmod(0o755)
    return {**os.environ, "PATH": f"{tmp_path}{os.pathsep}{os.environ['PATH']}"}


@pytest.mark.parametrize("settings", SETTINGS, ids=name)
@pytest.mark.parametrize(
    ("command", "asks"),
    [
        ("git commit -m x", True),
        ("git push", True),
        ("gh pr create", True),
        ("gh pr merge 1", True),
        ("cd x\ngit commit -m x", True),
        ("git status", False),
    ],
)
def test_commit_guard(settings, command, asks, environment, tmp_path):
    hooks = [
        hook["command"]
        for group in json.loads(read(settings))["hooks"]["PreToolUse"]
        for hook in group["hooks"]
        if "Blocked by guard" in hook["command"]
    ]
    assert hooks, "the commit confirmation hook is missing"
    # Run from a file, because Windows changes backslashes in command line arguments.
    script = tmp_path / "guard.sh"
    script.write_text(hooks[0], newline="\n")
    payload = json.dumps({"tool_name": "Bash", "tool_input": {"command": command}})
    result = subprocess.run(
        ["bash", script.as_posix()],
        input=payload,
        capture_output=True,
        text=True,
        env=environment,
        check=False,
    )
    assert ('"permissionDecision":"ask"' in result.stdout) == asks
