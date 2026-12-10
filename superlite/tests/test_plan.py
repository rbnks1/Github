import os, sys, unittest
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "scripts"))
from plan import schedule


def T(i, tier="sonnet", files=None, deps=()):
    return {"id": i, "tier": tier, "files": files or [i + ".py"], "deps": list(deps)}


class PlanTests(unittest.TestCase):
    def test_parallel_independent(self):
        r = schedule({"tasks": [T("a"), T("b"), T("c")]})
        self.assertTrue(r["ok"]); self.assertEqual(len(r["waves"]), 1)
        self.assertEqual(sorted(r["waves"][0]), ["a", "b", "c"])

    def test_deps_order(self):
        r = schedule({"tasks": [T("a"), T("b", deps=["a"]), T("c", deps=["b"])]})
        self.assertEqual(r["waves"], [["a"], ["b"], ["c"]])

    def test_cycle(self):
        r = schedule({"tasks": [T("a", deps=["b"]), T("b", deps=["a"])]})
        self.assertFalse(r["ok"]); self.assertIn("cycle", r["errors"][0])

    def test_file_conflict_serialized(self):
        r = schedule({"tasks": [T("a", files=["x.py"]), T("b", files=["x.py"])]})
        self.assertTrue(r["ok"]); self.assertEqual(len(r["waves"]), 2)

    def test_max_parallel(self):
        r = schedule({"tasks": [T(str(i)) for i in range(5)]}, max_parallel=2)
        self.assertEqual([len(w) for w in r["waves"]], [2, 2, 1])

    def test_errors(self):
        self.assertFalse(schedule({"tasks": []})["ok"])
        self.assertFalse(schedule({"tasks": [T("a", tier="opus")]})["ok"])
        self.assertFalse(schedule({"tasks": [T("a", deps=["zzz"])]})["ok"])
        self.assertFalse(schedule({"tasks": [T("a"), T("a")]})["ok"])

    def test_cost_saving(self):
        r = schedule({"tasks": [T("a", "haiku"), T("b", "haiku"), T("c", "sonnet")]})
        self.assertEqual(r["summary"]["relative_cost"], 5)
        self.assertEqual(r["summary"]["saving_vs_all_sonnet_pct"], 44)


if __name__ == "__main__":
    unittest.main()
