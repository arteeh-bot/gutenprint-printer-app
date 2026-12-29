"""Workflows that build the image must run `just validate` first, on every event."""

import unittest
from pathlib import Path

import yaml

WORKFLOWS = Path(__file__).resolve().parents[1] / ".github" / "workflows"
BUILD = "build oci/gutenprint-printer-app.bst"


def quick_checks_first(steps):
    """True if an unconditional, blocking `just validate` precedes the image build."""
    for step in steps:
        run = step.get("run", "")
        if BUILD in run or "just verify" in run:
            return False
        if run.strip() == "just validate" and not {"if", "continue-on-error"} & step.keys():
            return True
    return False


class QuickChecksOrderTests(unittest.TestCase):
    def test_image_jobs_run_quick_checks_before_the_build(self):
        for name, job in (("fsdk-ci.yml", "verify"), ("registry-actions.yml", "build")):
            with self.subTest(workflow=name):
                workflow = yaml.safe_load((WORKFLOWS / name).read_text())
                self.assertTrue(quick_checks_first(workflow["jobs"][job]["steps"]))

    def test_rejects_late_skippable_or_missing_checks(self):
        check = {"run": "just validate"}
        build = {"run": f"just bst {BUILD}"}
        self.assertTrue(quick_checks_first([check, build]))
        for steps in (
            [build, check],
            [{**check, "if": "env.FULL_BUILD != 'true'"}, build],
            [{**check, "continue-on-error": True}, build],
            [build],
        ):
            with self.subTest(steps=steps):
                self.assertFalse(quick_checks_first(steps))


if __name__ == "__main__":
    unittest.main()
