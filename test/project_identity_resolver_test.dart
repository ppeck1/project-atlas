import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_atlas/services/project_identity_resolver.dart';

void main() {
  group('ProjectIdentityResolver', () {
    const resolver = ProjectIdentityResolver();

    test(
      'reads capsule metadata and evidence counts without raw content',
      () async {
        final root = await Directory.systemTemp.createTemp(
          'project_identity_resolver_test_',
        );
        try {
          final projectDir = Directory(p.join(root.path, '.project'));
          Directory(
            p.join(projectDir.path, 'runs'),
          ).createSync(recursive: true);
          Directory(
            p.join(projectDir.path, 'atlas_outbox', 'imported'),
          ).createSync(recursive: true);
          Directory(
            p.join(projectDir.path, 'external_outbox', 'rejected'),
          ).createSync(recursive: true);
          File(
            p.join(projectDir.path, 'project_manifest.json'),
          ).writeAsStringSync(
            jsonEncode({
              'schema_version': '0.2',
              'project_id': 'project-atlas',
              'display_name': 'Project Atlas',
              'root': '.',
              'repo_kind': 'software',
              'visibility': 'public',
              'profiles': ['public_repo', 'software_project'],
              'canonical_docs': {
                'readme': 'README.md',
                'handoff': 'docs/HANDOFF.md',
                'variable_matrix': 'docs/VARIABLE_MATRIX.md',
              },
              'validation': {
                'required': ['flutter analyze'],
                'focused': <String>[],
                'smoke': <String>[],
                'manual': <String>[],
              },
              'protected_paths': <String>[],
              'generated_paths': <String>[],
              'secrets_policy': 'names-only',
              'atlas_sync': {
                'enabled': true,
                'mode': 'outbox',
                'project_key': 'project-atlas',
              },
              'external_sync': {
                'enabled': true,
                'mode': 'outbox',
                'authority': 'evidence-only',
                'project_key': 'project-atlas',
              },
              'git_policy': {
                'require_git': true,
                'commit_after_signable_run': true,
                'push_policy': 'manual',
                'allow_dirty_unrelated': false,
              },
            }),
          );
          File(p.join(projectDir.path, 'ops_capsule.json')).writeAsStringSync(
            jsonEncode({
              'schema_version': '0.2',
              'capsule_version': '0.2',
              'installed_from': 'test',
              'installed_at': '2026-01-01T00:00:00Z',
              'run_ledger_required': true,
              'repair_iteration_limit': 2,
              'readme_update_mode': 'audit-every-run',
              'variable_matrix_update_mode': 'audit-every-run',
              'handoff_update_mode': 'non-read-only',
              'subagent_policy': 'token-saving-default',
              'profiles': ['public_repo', 'software_project'],
            }),
          );
          File(
            p.join(projectDir.path, 'runs', 'latest.md'),
          ).writeAsStringSync('raw ledger content should not be embedded');
          File(
            p.join(projectDir.path, 'atlas_outbox', 'imported', 'run.json'),
          ).writeAsStringSync('{"summary":"do not embed"}');
          File(
            p.join(projectDir.path, 'external_outbox', 'rejected', 'run.json'),
          ).writeAsStringSync('{"summary":"do not embed"}');

          final capsule = await resolver.resolveCapsuleStatus(
            projectId: 'atlas',
            localPath: root.path,
          );
          final identity = await resolver.resolveIdentity(
            projectId: 'atlas',
            title: 'Atlas',
            status: 'active',
            localRegistry: {'id': 'registry-atlas'},
            localPath: root.path,
            repoRoot: root.path,
            githubRemote: {'fullName': 'ppeck1/project-atlas'},
          );

          expect(capsule.evidenceAvailability, 'local_evidence_present');
          expect(capsule.counts['runLedgers'], 1);
          expect(capsule.counts['atlasOutboxImported'], 1);
          expect(capsule.counts['secondaryOutboxRejected'], 1);
          expect(capsule.toJson()['secondarySync'], {
            'enabled': true,
            'mode': 'outbox',
            'authority': 'evidence-only',
            'project_key': 'project-atlas',
          });
          expect(capsule.toJson().toString(), isNot(contains('do not embed')));
          expect(identity.capsuleProjectId, 'project-atlas');
          expect(identity.githubRemote!['fullName'], 'ppeck1/project-atlas');
        } finally {
          await root.delete(recursive: true);
        }
      },
    );

    test('reports invalid metadata without throwing', () async {
      final root = await Directory.systemTemp.createTemp(
        'project_identity_resolver_invalid_test_',
      );
      try {
        final projectDir = Directory(p.join(root.path, '.project'));
        projectDir.createSync(recursive: true);
        File(
          p.join(projectDir.path, 'project_manifest.json'),
        ).writeAsStringSync('{not json');

        final capsule = await resolver.resolveCapsuleStatus(
          projectId: 'atlas',
          localPath: root.path,
        );

        expect(capsule.evidenceAvailability, 'metadata_missing');
        expect(capsule.errors.join('\n'), contains('invalid JSON'));
        expect(
          capsule.warnings.join('\n'),
          contains('ops_capsule file is missing'),
        );
      } finally {
        await root.delete(recursive: true);
      }
    });

    test('prefers canonical secondary integration evidence', () async {
      final root = await Directory.systemTemp.createTemp(
        'project_identity_resolver_precedence_test_',
      );
      try {
        final projectDir = Directory(p.join(root.path, '.project'))
          ..createSync(recursive: true);
        File(
          p.join(projectDir.path, 'project_manifest.json'),
        ).writeAsStringSync(
          jsonEncode({
            'project_id': 'example',
            'secondary_sync': {'mode': 'canonical'},
            'external_sync': {'mode': 'older'},
          }),
        );
        Directory(p.join(projectDir.path, 'secondary_outbox')).createSync();
        Directory(p.join(projectDir.path, 'external_outbox')).createSync();
        File(
          p.join(projectDir.path, 'secondary_outbox', 'canonical.json'),
        ).writeAsStringSync('{}');
        File(
          p.join(projectDir.path, 'external_outbox', 'older.json'),
        ).writeAsStringSync('{}');

        final capsule = await resolver.resolveCapsuleStatus(
          projectId: 'example',
          localPath: root.path,
        );

        expect(capsule.toJson()['secondarySync'], {'mode': 'canonical'});
        expect(capsule.counts['secondaryOutboxPending'], 1);

        File(
          p.join(projectDir.path, 'project_manifest.json'),
        ).writeAsStringSync(
          jsonEncode({
            'project_id': 'example',
            'secondary_sync': <String, Object?>{},
            'external_sync': {'mode': 'older'},
          }),
        );
        final emptyCanonical = await resolver.resolveCapsuleStatus(
          projectId: 'example',
          localPath: root.path,
        );
        expect(emptyCanonical.toJson()['secondarySync'], isEmpty);
      } finally {
        await root.delete(recursive: true);
      }
    });

    test('fails closed for ambiguous secondary integration evidence', () async {
      final root = await Directory.systemTemp.createTemp(
        'project_identity_resolver_ambiguity_test_',
      );
      try {
        final projectDir = Directory(p.join(root.path, '.project'))
          ..createSync(recursive: true);
        File(
          p.join(projectDir.path, 'project_manifest.json'),
        ).writeAsStringSync(
          jsonEncode({
            'project_id': 'example',
            'first_sync': <String, Object?>{},
            'second_sync': {'mode': 'second'},
          }),
        );
        for (final name in const ['first_outbox', 'second_outbox']) {
          final outbox = Directory(p.join(projectDir.path, name))..createSync();
          File(p.join(outbox.path, '$name.json')).writeAsStringSync('{}');
        }

        final capsule = await resolver.resolveCapsuleStatus(
          projectId: 'example',
          localPath: root.path,
        );

        expect(capsule.toJson()['secondarySync'], isEmpty);
        expect(capsule.counts['secondaryOutboxPending'], 0);
        expect(
          capsule.warnings.join('\n'),
          contains('Multiple secondary outbox candidates'),
        );
      } finally {
        await root.delete(recursive: true);
      }
    });

    test(
      'caches by source revision and refreshes for a newer revision',
      () async {
        final root = await Directory.systemTemp.createTemp(
          'project_identity_resolver_cache_test_',
        );
        try {
          final projectDir = Directory(p.join(root.path, '.project'))
            ..createSync(recursive: true);
          final manifest = File(
            p.join(projectDir.path, 'project_manifest.json'),
          );
          manifest.writeAsStringSync(jsonEncode({'project_id': 'first'}));

          final first = await resolver.resolveCapsuleStatus(
            projectId: 'cache-project',
            localPath: root.path,
            sourceRevision: 'revision-1',
          );
          manifest.writeAsStringSync(jsonEncode({'project_id': 'second'}));
          final cached = await resolver.resolveCapsuleStatus(
            projectId: 'cache-project',
            localPath: root.path,
            sourceRevision: 'revision-1',
          );
          final refreshed = await resolver.resolveCapsuleStatus(
            projectId: 'cache-project',
            localPath: root.path,
            sourceRevision: 'revision-2',
          );

          expect(first.projectManifest?['project_id'], 'first');
          expect(cached.projectManifest?['project_id'], 'first');
          expect(refreshed.projectManifest?['project_id'], 'second');
        } finally {
          await root.delete(recursive: true);
        }
      },
    );

    test('rejects oversized metadata before decoding', () async {
      final root = await Directory.systemTemp.createTemp(
        'project_identity_resolver_size_test_',
      );
      try {
        final projectDir = Directory(p.join(root.path, '.project'))
          ..createSync(recursive: true);
        File(
          p.join(projectDir.path, 'project_manifest.json'),
        ).writeAsStringSync(
          'x' * (ProjectIdentityResolver.maxMetadataBytes + 1),
        );

        final capsule = await resolver.resolveCapsuleStatus(
          projectId: 'oversized-project',
          localPath: root.path,
        );

        expect(capsule.projectManifest, isNull);
        expect(capsule.errors.join('\n'), contains('byte limit'));
      } finally {
        await root.delete(recursive: true);
      }
    });

    test('times out and cancels a capsule inspection', () async {
      final capsule = await resolver.resolveCapsuleStatus(
        projectId: 'timeout-project',
        localPath: Directory.systemTemp.path,
        timeout: Duration.zero,
      );

      expect(capsule.evidenceAvailability, 'inspection_timed_out');
      expect(capsule.errors.single, contains('timed out'));
    });
  });
}
