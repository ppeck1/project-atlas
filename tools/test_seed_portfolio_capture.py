import sqlite3
import tempfile
import unittest
from contextlib import closing
from pathlib import Path

from seed_portfolio_capture import seed_database


SCHEMA = """
CREATE TABLE projects (
  id TEXT PRIMARY KEY NOT NULL,
  title TEXT NOT NULL,
  owner TEXT,
  created_at INTEGER NOT NULL,
  description TEXT,
  desired_outcome TEXT,
  success_criteria TEXT,
  status TEXT NOT NULL DEFAULT 'active',
  category TEXT,
  phase TEXT,
  priority TEXT
);
CREATE TABLE stages (
  id TEXT PRIMARY KEY NOT NULL,
  project_id TEXT NOT NULL,
  title TEXT NOT NULL,
  position INTEGER NOT NULL,
  created_at INTEGER NOT NULL
);
CREATE TABLE work_items (
  id TEXT PRIMARY KEY NOT NULL,
  stage_id TEXT NOT NULL,
  title TEXT NOT NULL,
  description TEXT,
  owner TEXT,
  status TEXT NOT NULL DEFAULT 'next',
  priority TEXT NOT NULL DEFAULT 'normal',
  due_at INTEGER,
  updated_at INTEGER NOT NULL,
  created_at INTEGER NOT NULL,
  source TEXT,
  readiness TEXT NOT NULL DEFAULT 'ready',
  size TEXT NOT NULL DEFAULT 'medium',
  risk TEXT NOT NULL DEFAULT 'low_code',
  suggested_actor TEXT NOT NULL DEFAULT 'user',
  verification_needed TEXT NOT NULL DEFAULT 'none'
);
CREATE TABLE documents (
  id TEXT PRIMARY KEY NOT NULL,
  title TEXT NOT NULL,
  original_filename TEXT NOT NULL,
  extension TEXT,
  mime_type TEXT,
  project_id TEXT,
  source TEXT,
  status TEXT NOT NULL DEFAULT 'imported',
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  extracted_text TEXT,
  rendered_markdown TEXT
);
CREATE TABLE app_meta (
  key TEXT PRIMARY KEY NOT NULL,
  value TEXT NOT NULL
);
CREATE TABLE project_capsule_revisions (
  id TEXT PRIMARY KEY NOT NULL,
  project_id TEXT NOT NULL,
  revision_number INTEGER NOT NULL,
  parent_revision_id TEXT,
  content_hash TEXT NOT NULL,
  truth_json TEXT NOT NULL,
  changed_fields_json TEXT NOT NULL,
  actor_type TEXT NOT NULL,
  actor_label TEXT NOT NULL,
  source_kind TEXT NOT NULL,
  source_id TEXT,
  reason TEXT,
  accepted_at INTEGER NOT NULL,
  UNIQUE(project_id, revision_number)
);
CREATE TABLE project_capsule_ledger_checkpoints (
  project_id TEXT PRIMARY KEY NOT NULL,
  head_revision_id TEXT NOT NULL,
  head_revision_number INTEGER NOT NULL,
  revision_count INTEGER NOT NULL,
  head_content_hash TEXT NOT NULL,
  ledger_digest TEXT NOT NULL,
  dirty INTEGER NOT NULL DEFAULT 1,
  verified_at INTEGER NOT NULL
);
CREATE TABLE project_registry (
  id TEXT PRIMARY KEY NOT NULL,
  atlas_project_id TEXT,
  display_name TEXT NOT NULL,
  local_path TEXT NOT NULL UNIQUE,
  git_root TEXT,
  classification TEXT NOT NULL,
  review_state TEXT NOT NULL,
  source_role TEXT NOT NULL DEFAULT 'unresolved_candidate',
  source_type TEXT NOT NULL DEFAULT 'local_path',
  lifecycle_state TEXT NOT NULL DEFAULT 'active',
  authority_level TEXT NOT NULL DEFAULT 'candidate',
  precedence INTEGER NOT NULL DEFAULT 100,
  normalized_identity TEXT,
  notes TEXT,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  last_reviewed_at INTEGER
);
"""


class SeedPortfolioCaptureTest(unittest.TestCase):
    def setUp(self) -> None:
        self.temp = tempfile.TemporaryDirectory(prefix="portfolio-capture-test-")
        self.addCleanup(self.temp.cleanup)
        self.database_path = Path(self.temp.name) / "project_atlas.sqlite"
        with closing(sqlite3.connect(self.database_path)) as connection:
            connection.executescript(SCHEMA)
            connection.commit()

    def test_seeds_expected_public_fixture(self) -> None:
        seed_database(self.database_path)

        with closing(sqlite3.connect(self.database_path)) as connection:
            self.assertEqual(
                connection.execute("SELECT COUNT(*) FROM projects").fetchone()[0],
                3,
            )
            self.assertEqual(
                connection.execute("SELECT COUNT(*) FROM work_items").fetchone()[0],
                5,
            )
            self.assertEqual(
                connection.execute("SELECT COUNT(*) FROM documents").fetchone()[0],
                4,
            )
            self.assertEqual(
                connection.execute(
                    "SELECT COUNT(*) FROM project_registry"
                ).fetchone()[0],
                3,
            )
            self.assertEqual(
                connection.execute(
                    """
                    SELECT source_type
                    FROM project_registry
                    WHERE id = 'registry-portfolio-legacy-remote'
                    """
                ).fetchone()[0],
                "remote_url_legacy",
            )
            local_source = connection.execute(
                """
                SELECT local_path, git_root, normalized_identity
                FROM project_registry
                WHERE id = 'registry-portfolio-local'
                """
            ).fetchone()
            self.assertTrue(Path(local_source[0]).is_dir())
            self.assertEqual(local_source[0], local_source[1])
            self.assertEqual(local_source[2], local_source[0].lower())
            self.assertTrue(
                Path(local_source[0])
                .resolve()
                .is_relative_to(self.database_path.parent.resolve())
            )
            self.assertEqual(
                connection.execute(
                    "SELECT value FROM app_meta WHERE key = 'active_project_id'"
                ).fetchone()[0],
                "atlas-portfolio-demo",
            )
            self.assertEqual(
                connection.execute(
                    "SELECT COUNT(*) FROM project_capsule_revisions"
                ).fetchone()[0],
                3,
            )
            baseline = connection.execute(
                """
                SELECT revision_number, source_kind, truth_json, content_hash
                FROM project_capsule_revisions
                WHERE project_id = 'atlas-portfolio-demo'
                """
            ).fetchone()
            self.assertEqual(baseline[0], 1)
            self.assertEqual(baseline[1], "capture_fixture_baseline")
            self.assertIn('"schema":"atlas.project_capsule_truth.v1"', baseline[2])
            checkpoint = connection.execute(
                """
                SELECT head_revision_id, head_revision_number, revision_count,
                       head_content_hash, ledger_digest, dirty
                FROM project_capsule_ledger_checkpoints
                WHERE project_id = 'atlas-portfolio-demo'
                """
            ).fetchone()
            self.assertEqual(checkpoint[0], "capsule-baseline-atlas-portfolio-demo")
            self.assertEqual(checkpoint[1:3], (1, 1))
            self.assertEqual(checkpoint[3], baseline[3])
            self.assertEqual(len(checkpoint[4]), 64)
            self.assertEqual(checkpoint[5], 0)

    def test_refuses_to_overwrite_seeded_database(self) -> None:
        seed_database(self.database_path)

        with self.assertRaisesRegex(RuntimeError, "not empty"):
            seed_database(self.database_path)


if __name__ == "__main__":
    unittest.main()
