"""Run the full Lua checker against temporary mixed repository workspaces."""

import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

TOOLS = Path(__file__).resolve().parent


class WorkspaceChecks(unittest.TestCase):
    def setUp(self):
        self.temporary = tempfile.TemporaryDirectory(prefix="plugin wiki workspaces ")
        self.addCleanup(self.temporary.cleanup)
        self.root = Path(self.temporary.name)
        self.repos = self.root / "repos"
        self.wiki = self.repos / "venue-reader.nvim.wiki"
        self.wiki.mkdir(parents=True)
        (self.root / "workspaces").mkdir()
        shutil.copytree(TOOLS, self.wiki / "tools", ignore=shutil.ignore_patterns("__pycache__"))
        (self.wiki / "Home.md").write_text("# Home\n[Topic](Topic.md)\n")
        (self.wiki / "_Sidebar.md").write_text("[Topic](Topic.md)\n")
        (self.wiki / "Topic.md").write_text("# Topic\n")
        for name, marker in (("venue-reader", "Cargo.toml"), ("venue-reader.wiki", "Home.md"), ("venue-reader.nvim", "lua/venue-reader/init.lua")):
            path = self.repos / name / marker
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text("")
        plugin = self.repos / "venue-reader.nvim"
        (plugin / "README.md").write_text("# Plugin\n")
        (plugin / "doc").mkdir()
        for name in ("venue-reader.txt", "venue-reader-development.txt"):
            (plugin / "doc" / name).write_text("*" + name + "*\nHelp text.\n")
        self.git("init", "-q")
        self.git("add", ".")
        self.git("-c", "user.name=Test", "-c", "user.email=test@example.invalid", "commit", "-qm", "fixture")
        self.environment = {key: value for key, value in os.environ.items() if not key.startswith("VENUE_READER_DOC_")}
        self.environment["NVIM_LOG_FILE"] = str(self.root / "nvim.log")

    def git(self, *arguments):
        subprocess.run(["git", "-C", str(self.wiki), *arguments], check=True, capture_output=True)

    def feature(self, name):
        path = self.root / "workspaces" / name / "venue-reader.nvim.wiki"
        self.git("worktree", "add", "-qb", name.replace(" ", "-"), str(path))
        return path

    def run_checker(self, owner=None, cwd=None, **overrides):
        return subprocess.run(
            ["nvim", "--headless", "-u", "NONE", "-i", "NONE", "-l", str((owner or self.wiki) / "tools/check_docs.lua")],
            cwd=cwd or self.root, env=dict(self.environment, **overrides),
            capture_output=True, text=True, check=False,
        )

    def assert_success(self, result):
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

    def test_main_and_wiki_only_checkouts(self):
        self.assert_success(self.run_checker())
        feature = self.feature("wiki only")
        result = self.run_checker(owner=feature)
        self.assert_success(result)
        output = result.stdout + result.stderr
        self.assertIn(str(feature), output)
        self.assertIn(str(self.repos / "venue-reader.nvim"), output)

    def test_current_feature_selects_changed_plugin(self):
        first = self.feature("first")
        second = self.feature("second")
        plugin = second.parent / "venue-reader.nvim"
        shutil.copytree(self.repos / "venue-reader.nvim", plugin)
        result = self.run_checker(owner=first, cwd=second)
        self.assert_success(result)
        output = result.stdout + result.stderr
        self.assertIn(str(plugin), output)
        self.assertIn(str(second), output)
        self.assertNotIn(str(first), output)

    def test_invalid_feature_and_overrides(self):
        feature = self.feature("invalid")
        plugin = feature.parent / "venue-reader.nvim"
        plugin.symlink_to(self.root / "missing")
        result = self.run_checker(owner=feature)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn(str(plugin), result.stderr)
        self.assert_success(self.run_checker(owner=feature, VENUE_READER_DOC_PLUGIN=str(self.repos / "venue-reader.nvim")))
        result = self.run_checker(VENUE_READER_DOC_SERVER=str(self.root / "missing"))
        self.assertNotEqual(result.returncode, 0)

    def test_missing_permanent_input_fails(self):
        (self.repos / "venue-reader/Cargo.toml").unlink()
        result = self.run_checker()
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Invalid venue-reader checkout", result.stderr)

    def test_adjacent_checkouts(self):
        adjacent = self.root / "adjacent"
        self.repos.rename(adjacent)
        self.wiki = adjacent / "venue-reader.nvim.wiki"
        self.assert_success(self.run_checker())


if __name__ == "__main__":
    unittest.main()
