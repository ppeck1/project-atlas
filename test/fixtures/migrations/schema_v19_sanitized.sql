-- Generated from Project Atlas schema v19 commit 7c7d0eb.
-- Sanitized deterministic migration fixture; contains no private data.
BEGIN TRANSACTION;
CREATE TABLE "app_meta" ("key" TEXT NOT NULL, "value" TEXT NOT NULL, PRIMARY KEY ("key"));
INSERT INTO "app_meta" VALUES('active_project_id','project-public');
CREATE TABLE "contacts" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, "title" TEXT NULL, "phone" TEXT NULL, "alternate_phone" TEXT NULL, "email" TEXT NULL, "website" TEXT NULL, "business_name" TEXT NULL, "notes" TEXT NULL, "photo_path" TEXT NULL, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE "daily_reviews" ("id" TEXT NOT NULL, "review_date" INTEGER NOT NULL, "summary" TEXT NOT NULL, "created_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE "document_links" ("id" TEXT NOT NULL, "document_id" TEXT NOT NULL REFERENCES documents (id), "entity_type" TEXT NOT NULL, "entity_id" TEXT NOT NULL, "created_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE "documents" ("id" TEXT NOT NULL, "title" TEXT NOT NULL, "original_filename" TEXT NOT NULL, "stored_path" TEXT NULL, "mime_type" TEXT NULL, "extension" TEXT NULL, "project_id" TEXT NULL REFERENCES projects (id), "source" TEXT NULL, "status" TEXT NOT NULL DEFAULT 'imported', "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "metadata_json" TEXT NULL, "extracted_text" TEXT NULL, "rendered_markdown" TEXT NULL, "parse_error" TEXT NULL, PRIMARY KEY ("id"));
INSERT INTO "documents" VALUES('document-public','Public document','public.txt',NULL,NULL,NULL,NULL,NULL,'imported',1704067200,1704067200,NULL,NULL,NULL,NULL);
CREATE TABLE "drafts" ("id" TEXT NOT NULL, "project_id" TEXT NULL REFERENCES projects (id), "work_item_id" TEXT NULL REFERENCES work_items (id), "kind" TEXT NOT NULL, "title" TEXT NOT NULL, "body" TEXT NOT NULL, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "input_json" TEXT NULL, "accepted" INTEGER NOT NULL DEFAULT 0 CHECK ("accepted" IN (0, 1)), PRIMARY KEY ("id"));
CREATE TABLE "event_log" ("id" TEXT NOT NULL, "timestamp" INTEGER NOT NULL, "level" TEXT NOT NULL, "area" TEXT NOT NULL, "action" TEXT NOT NULL, "entity_type" TEXT NULL, "entity_id" TEXT NULL, "input_json" TEXT NULL, "output_json" TEXT NULL, "error" TEXT NULL, "stack_trace" TEXT NULL, "correlation_id" TEXT NULL, PRIMARY KEY ("id"));
CREATE TABLE llm_task_queue (
      id TEXT NOT NULL PRIMARY KEY,
      project_id TEXT NOT NULL,
      work_item_id TEXT NULL,
      title TEXT NOT NULL,
      objective TEXT NOT NULL,
      context_json TEXT NOT NULL,
      priority TEXT NOT NULL DEFAULT 'normal',
      status TEXT NOT NULL DEFAULT 'pending',
      created_by TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      leased_by TEXT NULL,
      leased_at INTEGER NULL,
      lease_expires_at INTEGER NULL,
      attempts INTEGER NOT NULL DEFAULT 0,
      result_json TEXT NULL,
      error TEXT NULL,
      review_draft_id TEXT NULL,
      completed_at INTEGER NULL
    );
INSERT INTO "llm_task_queue" VALUES('queue-public','project-public','work-public','Preserve legacy queue row','Prove current migration without private data.','{}','normal','pending','ui',1704067260000,1704067260000,NULL,NULL,NULL,0,NULL,NULL,NULL,NULL);
CREATE TABLE "local_project_refresh_items" ("id" TEXT NOT NULL, "registry_id" TEXT NOT NULL REFERENCES project_registry (id), "source_kind" TEXT NOT NULL, "source_key" TEXT NOT NULL, "target_type" TEXT NOT NULL, "target_id" TEXT NOT NULL, "source_fingerprint" TEXT NOT NULL, "last_imported_at" INTEGER NOT NULL, PRIMARY KEY ("id"), UNIQUE(registry_id, source_kind, source_key));
CREATE TABLE "media_links" ("id" TEXT NOT NULL, "media_id" TEXT NOT NULL REFERENCES project_media (id), "entity_type" TEXT NOT NULL, "entity_id" TEXT NOT NULL, "created_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE "outbox_messages" ("id" TEXT NOT NULL, "channel" TEXT NOT NULL, "title" TEXT NOT NULL, "body" TEXT NOT NULL, "sent_at" INTEGER NULL, "created_at" INTEGER NOT NULL, "status" TEXT NOT NULL DEFAULT 'pending', "error" TEXT NULL, PRIMARY KEY ("id"));
CREATE TABLE "project_decisions" ("id" TEXT NOT NULL, "project_id" TEXT NOT NULL REFERENCES projects (id), "title" TEXT NOT NULL, "ctx" TEXT NULL, "decider" TEXT NULL, "created_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE project_enrichment_findings (
      id TEXT NOT NULL PRIMARY KEY,
      run_id TEXT NOT NULL,
      project_id TEXT NULL,
      registry_id TEXT NULL,
      severity TEXT NOT NULL,
      category TEXT NOT NULL,
      title TEXT NOT NULL,
      detail TEXT NULL,
      evidence_json TEXT NOT NULL,
      status TEXT NOT NULL,
      created_at INTEGER NOT NULL
    );
CREATE TABLE project_enrichment_proposals (
      id TEXT NOT NULL PRIMARY KEY,
      run_id TEXT NOT NULL,
      project_id TEXT NULL,
      registry_id TEXT NULL,
      worker TEXT NOT NULL,
      proposal_type TEXT NOT NULL,
      title TEXT NOT NULL,
      detail TEXT NULL,
      payload_json TEXT NOT NULL,
      confidence INTEGER NOT NULL,
      status TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      applied_at INTEGER NULL
    );
CREATE TABLE project_enrichment_runs (
      id TEXT NOT NULL PRIMARY KEY,
      started_at INTEGER NOT NULL,
      completed_at INTEGER NULL,
      status TEXT NOT NULL,
      scope_json TEXT NOT NULL,
      registry_entries INTEGER NOT NULL DEFAULT 0,
      linked_projects INTEGER NOT NULL DEFAULT 0,
      refreshed_projects INTEGER NOT NULL DEFAULT 0,
      created_items INTEGER NOT NULL DEFAULT 0,
      updated_items INTEGER NOT NULL DEFAULT 0,
      unchanged_items INTEGER NOT NULL DEFAULT 0,
      skipped_items INTEGER NOT NULL DEFAULT 0,
      failed_projects INTEGER NOT NULL DEFAULT 0,
      summary_considered INTEGER NOT NULL DEFAULT 0,
      summary_refreshed INTEGER NOT NULL DEFAULT 0,
      summary_skipped INTEGER NOT NULL DEFAULT 0,
      summary_failed INTEGER NOT NULL DEFAULT 0,
      findings INTEGER NOT NULL DEFAULT 0,
      open_findings INTEGER NOT NULL DEFAULT 0,
      warnings_json TEXT NOT NULL,
      output_json TEXT NOT NULL
    );
CREATE TABLE project_enrichment_steps (
      id TEXT NOT NULL PRIMARY KEY,
      run_id TEXT NOT NULL,
      worker TEXT NOT NULL,
      title TEXT NOT NULL,
      status TEXT NOT NULL,
      started_at INTEGER NOT NULL,
      completed_at INTEGER NULL,
      considered INTEGER NOT NULL DEFAULT 0,
      created_items INTEGER NOT NULL DEFAULT 0,
      updated_items INTEGER NOT NULL DEFAULT 0,
      skipped_items INTEGER NOT NULL DEFAULT 0,
      failed_items INTEGER NOT NULL DEFAULT 0,
      findings INTEGER NOT NULL DEFAULT 0,
      proposals INTEGER NOT NULL DEFAULT 0,
      warnings_json TEXT NOT NULL,
      output_json TEXT NOT NULL
    );
CREATE TABLE project_git_remotes (
      id TEXT NOT NULL PRIMARY KEY,
      project_id TEXT NOT NULL,
      registry_id TEXT NULL,
      provider TEXT NOT NULL,
      owner TEXT NOT NULL,
      repo TEXT NOT NULL,
      remote_url TEXT NOT NULL,
      html_url TEXT NULL,
      visibility TEXT NULL,
      default_branch TEXT NULL,
      online_head_sha TEXT NULL,
      is_private INTEGER NULL,
      is_fork INTEGER NULL,
      is_archived INTEGER NULL,
      checked_at INTEGER NOT NULL,
      remote_updated_at INTEGER NULL,
      remote_pushed_at INTEGER NULL,
      error TEXT NULL,
      raw_json TEXT NULL
    );
CREATE TABLE "project_media" ("id" TEXT NOT NULL, "project_id" TEXT NOT NULL, "title" TEXT NOT NULL, "original_filename" TEXT NOT NULL, "stored_path" TEXT NOT NULL, "media_type" TEXT NOT NULL DEFAULT 'file', "mime_type" TEXT NULL, "extension" TEXT NULL, "byte_size" INTEGER NULL, "file_modified_at" INTEGER NULL, "caption" TEXT NULL, "is_cover" INTEGER NOT NULL DEFAULT 0 CHECK ("is_cover" IN (0, 1)), "source" TEXT NULL, "metadata_json" TEXT NULL, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE "project_observations" ("id" TEXT NOT NULL, "registry_id" TEXT NULL REFERENCES project_registry (id), "scan_run_id" TEXT NOT NULL REFERENCES project_scan_runs (id), "observed_path" TEXT NOT NULL, "classification_guess" TEXT NOT NULL, "confidence" INTEGER NOT NULL, "branch" TEXT NULL, "head_sha" TEXT NULL, "dirty_count" INTEGER NULL, "remote_url" TEXT NULL, "marker_files_json" TEXT NOT NULL, "warnings_json" TEXT NOT NULL, "raw_json" TEXT NOT NULL, "observed_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE "project_people" ("id" TEXT NOT NULL, "project_id" TEXT NOT NULL REFERENCES projects (id), "name" TEXT NOT NULL, "role" TEXT NULL, "authority" TEXT NULL, "created_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE "project_registry" ("id" TEXT NOT NULL, "atlas_project_id" TEXT NULL REFERENCES projects (id), "display_name" TEXT NOT NULL, "local_path" TEXT NOT NULL, "git_root" TEXT NULL, "classification" TEXT NOT NULL, "review_state" TEXT NOT NULL, "notes" TEXT NULL, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, "last_reviewed_at" INTEGER NULL, PRIMARY KEY ("id"), UNIQUE(local_path));
CREATE TABLE "project_risks" ("id" TEXT NOT NULL, "project_id" TEXT NOT NULL REFERENCES projects (id), "title" TEXT NOT NULL, "desc" TEXT NULL, "severity" TEXT NOT NULL DEFAULT 'medium', "created_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE "project_runtime_profiles" ("id" TEXT NOT NULL, "project_id" TEXT NOT NULL REFERENCES projects (id), "enabled" INTEGER NOT NULL DEFAULT 0 CHECK ("enabled" IN (0, 1)), "working_directory" TEXT NULL, "launch_command" TEXT NULL, "stop_command" TEXT NULL, "test_commands_json" TEXT NOT NULL DEFAULT '[]', "ports_json" TEXT NOT NULL DEFAULT '[]', "urls_json" TEXT NOT NULL DEFAULT '[]', "health_urls_json" TEXT NOT NULL DEFAULT '[]', "notes" TEXT NULL, "autostart" INTEGER NOT NULL DEFAULT 0 CHECK ("autostart" IN (0, 1)), "capsule_enabled" INTEGER NOT NULL DEFAULT 1 CHECK ("capsule_enabled" IN (0, 1)), "capsule_mode" TEXT NOT NULL DEFAULT 'check', "capsule_source_path" TEXT NULL, "capsule_profile" TEXT NULL, "import_source" TEXT NULL, "last_imported_at" INTEGER NULL, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, PRIMARY KEY ("id"), UNIQUE(project_id));
CREATE TABLE "project_runtime_runs" ("id" TEXT NOT NULL, "profile_id" TEXT NOT NULL REFERENCES project_runtime_profiles (id), "project_id" TEXT NOT NULL REFERENCES projects (id), "action" TEXT NOT NULL, "command" TEXT NULL, "status" TEXT NOT NULL, "started_at" INTEGER NOT NULL, "completed_at" INTEGER NULL, "exit_code" INTEGER NULL, "output_text" TEXT NULL, "error_text" TEXT NULL, "capsule_status" TEXT NULL, "capsule_output_text" TEXT NULL, "metadata_json" TEXT NULL, PRIMARY KEY ("id"));
CREATE TABLE "project_scan_runs" ("id" TEXT NOT NULL, "roots_json" TEXT NOT NULL, "started_at" INTEGER NOT NULL, "completed_at" INTEGER NULL, "status" TEXT NOT NULL, "total_seen" INTEGER NOT NULL DEFAULT 0, "candidates" INTEGER NOT NULL DEFAULT 0, "ignored" INTEGER NOT NULL DEFAULT 0, "warnings_json" TEXT NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE "project_tags" ("project_id" TEXT NOT NULL, "tag_id" TEXT NOT NULL, "created_at" INTEGER NOT NULL, PRIMARY KEY ("project_id", "tag_id"));
CREATE TABLE "projects" ("id" TEXT NOT NULL, "title" TEXT NOT NULL, "owner" TEXT NULL, "created_at" INTEGER NOT NULL, "description" TEXT NULL, "desired_outcome" TEXT NULL, "success_criteria" TEXT NULL, "status" TEXT NOT NULL DEFAULT 'active', "category" TEXT NULL, "deleted_at" INTEGER NULL, "delete_reason" TEXT NULL, "phase" TEXT NULL, "priority" TEXT NULL, "scope_included" TEXT NULL, "scope_excluded" TEXT NULL, "outcome_summary" TEXT NULL, "lessons_learned" TEXT NULL, PRIMARY KEY ("id"));
INSERT INTO "projects" VALUES('project-public','Public Migration Project',NULL,1704067200,'Sanitized fixture description.
Local path: C:\fixture\public-project','Preserve deterministic public rows.',NULL,'active',NULL,NULL,NULL,NULL,NULL,'Local project root: C:\fixture\public-project',NULL,NULL,NULL);
CREATE TABLE "stages" ("id" TEXT NOT NULL, "project_id" TEXT NOT NULL REFERENCES projects (id), "title" TEXT NOT NULL, "owner" TEXT NULL, "position" INTEGER NOT NULL, "created_at" INTEGER NOT NULL, "bottleneck_owner" TEXT NULL, "is_bottleneck" INTEGER NOT NULL DEFAULT 0 CHECK ("is_bottleneck" IN (0, 1)), PRIMARY KEY ("id"));
INSERT INTO "stages" VALUES('stage-public','project-public','Tasks',NULL,0,1704067200,NULL,0);
CREATE TABLE "tags" ("id" TEXT NOT NULL, "name" TEXT NOT NULL, "color" TEXT NULL, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, PRIMARY KEY ("id"), UNIQUE(name));
CREATE TABLE "work_item_analyses" ("id" TEXT NOT NULL, "work_item_id" TEXT NOT NULL REFERENCES work_items (id), "prompt" TEXT NOT NULL, "output" TEXT NOT NULL, "model" TEXT NULL, "created_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE "work_item_notes" ("id" TEXT NOT NULL, "work_item_id" TEXT NOT NULL REFERENCES work_items (id), "body" TEXT NOT NULL, "created_at" INTEGER NOT NULL, "updated_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE work_item_tags (
      work_item_id TEXT NOT NULL,
      tag_id TEXT NOT NULL,
      created_at INTEGER NOT NULL,
      PRIMARY KEY (work_item_id, tag_id)
    );
CREATE TABLE "work_items" ("id" TEXT NOT NULL, "stage_id" TEXT NOT NULL REFERENCES stages (id), "title" TEXT NOT NULL, "description" TEXT NULL, "owner" TEXT NULL, "status" TEXT NOT NULL DEFAULT 'next', "priority" TEXT NOT NULL DEFAULT 'normal', "due_at" INTEGER NULL, "updated_at" INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)), "created_at" INTEGER NOT NULL, "blocked_reason" TEXT NULL, "source" TEXT NULL, "phone_queue" INTEGER NOT NULL DEFAULT 0 CHECK ("phone_queue" IN (0, 1)), "completed" INTEGER NOT NULL DEFAULT 0 CHECK ("completed" IN (0, 1)), PRIMARY KEY ("id"));
INSERT INTO "work_items" VALUES('work-public','stage-public','Preserve legacy work','Sanitized deterministic migration row.','operator','next','high',NULL,1704067260,1704067260,NULL,NULL,0,0);
CREATE INDEX idx_media_links_entity ON media_links(entity_type, entity_id, created_at DESC);
CREATE INDEX idx_media_links_media ON media_links(media_id);
CREATE INDEX idx_project_runtime_runs_project_started ON project_runtime_runs(project_id, started_at DESC);
CREATE INDEX idx_project_git_remotes_project ON project_git_remotes(project_id, checked_at DESC);
CREATE INDEX idx_project_enrichment_runs_started ON project_enrichment_runs(started_at DESC);
CREATE INDEX idx_project_enrichment_findings_run ON project_enrichment_findings(run_id, severity, category);
CREATE INDEX idx_project_enrichment_findings_project ON project_enrichment_findings(project_id, status);
CREATE INDEX idx_project_enrichment_steps_run ON project_enrichment_steps(run_id, started_at);
CREATE INDEX idx_project_enrichment_proposals_run ON project_enrichment_proposals(run_id, status);
CREATE INDEX idx_project_enrichment_proposals_project ON project_enrichment_proposals(project_id, status);
CREATE INDEX idx_llm_task_queue_project_status ON llm_task_queue(project_id, status, updated_at DESC);
CREATE INDEX idx_llm_task_queue_claim ON llm_task_queue(status, priority, created_at);
CREATE INDEX idx_llm_task_queue_work_item ON llm_task_queue(work_item_id);
PRAGMA user_version = 19;
COMMIT;
