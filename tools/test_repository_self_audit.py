import tempfile
import unittest
from pathlib import Path

from repository_self_audit import audit_release, audit_repository


class RepositorySelfAuditTest(unittest.TestCase):
    def test_current_repository_metadata_and_captures_pass(self) -> None:
        repo = Path(__file__).resolve().parents[1]
        self.assertEqual(audit_repository(repo), [])

    def test_release_scan_rejects_private_artifact_types(self) -> None:
        with tempfile.TemporaryDirectory() as temporary:
            release = Path(temporary)
            (release / "project_atlas.sqlite").write_bytes(b"private")
            self.assertTrue(audit_release(release))


if __name__ == "__main__":
    unittest.main()
