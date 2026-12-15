"""Synthetische tests voor de repo-controle; geen ROM's of gamecode nodig."""
from pathlib import Path
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from check_repository import (  # noqa: E402
    IndexEntry,
    RepositoryError,
    blocked_reason,
    parse_index,
    read_git_index,
    violations,
)


class PathPolicyTests(unittest.TestCase):
    def test_blocks_local_and_binary_paths(self):
        cases = [
            "game/test.gba",
            "GAME/fake.txt",
            "gen/game.c",
            "build/Release/test.exe",
            "blobs/TEST.GBA",
            "out/local.dll",
            "x/.vs/cache/test.txt",
            "field.sav",
            "trace.awr",
            "clip.mp4",
            "libtest.so.1",
            "save.state.4",
            ".env.local",
            "id_rsa",
            "external/sample.zip",
        ]
        for case in cases:
            with self.subTest(path=case):
                self.assertIsNotNone(blocked_reason(case))

    def test_allows_documentation_source_and_submodule(self):
        cases = [
            ".gitignore",
            ".gitmodules",
            "README.md",
            "docs/screenshots/menus.png",
            "docs/bronmanifest.json",
            "tools/check_repository.py",
            "examples/native-compiler-check/probe.c",
            "tests/test-toolchain.ps1",
            ".env.example",
            ".env.template",
            "ext/gbarecomp",
        ]
        for case in cases:
            with self.subTest(path=case):
                self.assertIsNone(blocked_reason(case))

    def test_nul_delimited_index_handles_unusual_names(self):
        raw = (
            b"100644 abc 0\tdocs/file with spaces.md\0"
            b"100644 def 2\tlocal\tfile.sav\0"
            b"160000 abc 0\text/gbarecomp\0"
        )
        entries = parse_index(raw)
        self.assertEqual(entries[0].path, "docs/file with spaces.md")
        self.assertEqual(entries[1].path, "local\tfile.sav")
        self.assertEqual(entries[2].mode, "160000")
        self.assertEqual(entries[1].stage, 2)
        self.assertEqual(len(violations(entries)), 1)

    def test_invalid_index_data_fails(self):
        with self.assertRaises(RepositoryError):
            parse_index(b"invalid record\0")

    def test_merge_stages_are_deduplicated(self):
        rows = [
            IndexEntry("100644", 1, "private/test.sav"),
            IndexEntry("100644", 2, "private/test.sav"),
            IndexEntry("100644", 3, "private/test.sav"),
        ]
        self.assertEqual(len(violations(rows)), 1)


@unittest.skipUnless(shutil.which("git"), "Git is niet beschikbaar")
class GitFixtureTests(unittest.TestCase):
    def run_git(self, root, *args):
        return subprocess.run(
            ["git", "-C", str(root), *args],
            check=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
        )

    def test_real_index_ignores_cache_and_detects_forced_fixture(self):
        with tempfile.TemporaryDirectory(prefix="repo-hygiene-test-") as directory:
            root = Path(directory)
            self.run_git(root, "init", "--quiet")
            policy = Path(__file__).resolve().parents[1] / ".gitignore"
            shutil.copyfile(policy, root / ".gitignore")
            (root / "readme.txt").write_text("synthetische documentatie", encoding="utf-8")
            (root / ".vs").mkdir()
            (root / ".vs/cache.vsidx").write_text("gebouwd IDE-cachefixture", encoding="utf-8")
            self.run_git(root, "add", ".")
            tracked = read_git_index(root)
            self.assertEqual(violations(tracked), [])
            self.assertNotIn(".vs/cache.vsidx", {row.path for row in tracked})

            # Uitsluitend een tekstfixture met een uitgesloten bestandsnaam.
            fixture = root / "synthetic.sav"
            fixture.write_text("test: geen speldata", encoding="utf-8")
            self.run_git(root, "add", "-f", "--", fixture.name)
            # Het beleid leest de Git-index, niet het bestand op de schijf.
            fixture.unlink()
            found = violations(read_git_index(root))
            self.assertEqual([path for path, _ in found], ["synthetic.sav"])

            self.run_git(root, "rm", "--cached", "--", fixture.name)
            self.assertEqual(violations(read_git_index(root)), [])

    def test_non_repository_fails(self):
        with tempfile.TemporaryDirectory(prefix="repo-hygiene-no-git-") as directory:
            with self.assertRaises(RepositoryError):
                read_git_index(Path(directory))

    def test_nested_directory_is_not_silently_scanned_as_root(self):
        with tempfile.TemporaryDirectory(prefix="repo-hygiene-nested-") as directory:
            root = Path(directory)
            self.run_git(root, "init", "--quiet")
            (root / "nested").mkdir()
            with self.assertRaises(RepositoryError):
                read_git_index(root / "nested")


if __name__ == "__main__":
    unittest.main()
