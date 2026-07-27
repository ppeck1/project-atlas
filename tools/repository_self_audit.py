"""Fail-closed Project Atlas metadata, capture, privacy, and artifact audit."""

from __future__ import annotations

import argparse
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path


MAX_RELEASE_FILES = 5_000
MAX_RELEASE_BYTES = 1024 * 1024 * 1024
PRIVATE_SUFFIXES = {".db", ".env", ".key", ".pem", ".pfx", ".sqlite"}
RELEASE_SECRET_MARKERS = (
    b"-----BEGIN PRIVATE KEY-----",
    b"-----BEGIN OPENSSH PRIVATE KEY-----",
    b"ghp_",
    b"sk-proj-",
    b"xoxb-",
)


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as source:
        for chunk in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def canonical_text_sha256(path: Path) -> str:
    text = path.read_text(encoding="utf-8")
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def _pubspec_version(repo: Path) -> str:
    text = (repo / "pubspec.yaml").read_text(encoding="utf-8")
    match = re.search(r"^version:\s*([^\s]+)\s*$", text, re.MULTILINE)
    if not match:
        raise ValueError("pubspec.yaml has no version.")
    return match.group(1)


def _schema_version(repo: Path) -> int:
    text = (repo / "lib/db/app_db.dart").read_text(encoding="utf-8")
    match = re.search(r"int get schemaVersion => (\d+);", text)
    if not match:
        raise ValueError("AppDb schema version could not be read.")
    return int(match.group(1))


def audit_repository(repo: Path) -> list[str]:
    errors: list[str] = []
    manifest_path = repo / "docs/screenshots/capture_manifest.json"
    try:
        manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as error:
        return [f"Capture manifest is unavailable: {error}"]
    if manifest.get("schema") != "project_atlas_capture_manifest_v1":
        errors.append("Capture manifest schema is invalid.")

    try:
        package_version = _pubspec_version(repo)
        schema_version = _schema_version(repo)
    except (OSError, ValueError) as error:
        errors.append(str(error))
        return errors
    if manifest.get("applicationVersion") != package_version:
        errors.append("Capture application version does not match pubspec.")
    if manifest.get("schemaVersion") != schema_version:
        errors.append("Capture schema version does not match AppDb.")

    fixture = manifest.get("fixture")
    if not isinstance(fixture, dict):
        errors.append("Capture fixture descriptor is missing.")
    else:
        fixture_path = repo / str(fixture.get("source", ""))
        if (
            not fixture_path.is_file()
            or fixture.get("sha256") != canonical_text_sha256(fixture_path)
        ):
            errors.append("Capture fixture hash does not match.")

    captures = manifest.get("captures")
    if not isinstance(captures, list):
        errors.append("Capture inventory is missing.")
        captures = []
    declared = set()
    for item in captures:
        if not isinstance(item, dict):
            errors.append("Capture descriptor is invalid.")
            continue
        name = item.get("name")
        if not isinstance(name, str) or Path(name).name != name or name in declared:
            errors.append("Capture name is invalid or duplicated.")
            continue
        declared.add(name)
        path = manifest_path.parent / name
        if not path.is_file():
            errors.append(f"Capture is missing: {name}")
            continue
        if item.get("bytes") != path.stat().st_size or item.get("sha256") != sha256(path):
            errors.append(f"Capture integrity mismatch: {name}")
    actual = {path.name for path in manifest_path.parent.glob("*.png")}
    if actual != declared:
        errors.append("Capture manifest inventory is not exact.")
    stale = sorted(
        path.name
        for path in manifest_path.parent.iterdir()
        if path.is_file() and path.suffix.lower() in {".jpg", ".jpeg"}
    )
    if stale:
        errors.append(f"Stale capture formats remain: {', '.join(stale)}")

    generated = (repo / "lib/app/build_metadata.dart").read_text(encoding="utf-8")
    if f"const atlasPackageVersion = '{package_version}';" not in generated:
        errors.append("Generated build metadata does not match pubspec.")

    tracked = subprocess.run(
        ["git", "ls-files", "-z"],
        cwd=repo,
        check=False,
        capture_output=True,
    )
    tracked_paths = (
        [repo / item.decode("utf-8") for item in tracked.stdout.split(b"\0") if item]
        if tracked.returncode == 0
        else []
    )
    private_files = sorted(
        str(path.relative_to(repo))
        for path in tracked_paths
        if path.is_file()
        and path.suffix.lower() in PRIVATE_SUFFIXES
    )
    if private_files:
        errors.append(f"Private artifact types are tracked locally: {private_files[:10]}")
    return errors


def audit_release(release_dir: Path) -> list[str]:
    errors: list[str] = []
    if not release_dir.is_dir():
        return [f"Release directory is missing: {release_dir}"]
    files = [path for path in release_dir.rglob("*") if path.is_file()]
    total_bytes = sum(path.stat().st_size for path in files)
    if len(files) > MAX_RELEASE_FILES:
        errors.append(f"Release contains too many files: {len(files)}")
    if total_bytes > MAX_RELEASE_BYTES:
        errors.append(f"Release is too large: {total_bytes} bytes")
    for path in files:
        if path.suffix.lower() in PRIVATE_SUFFIXES:
            errors.append(f"Private artifact type in release: {path.name}")
            continue
        if path.stat().st_size > 32 * 1024 * 1024:
            continue
        payload = path.read_bytes()
        marker = next((item for item in RELEASE_SECRET_MARKERS if item in payload), None)
        if marker is not None:
            errors.append(f"Secret marker in release file: {path.name}")
    return errors


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--repo",
        type=Path,
        default=Path(__file__).resolve().parents[1],
    )
    parser.add_argument("--release-dir", type=Path)
    args = parser.parse_args()
    errors = audit_repository(args.repo.resolve())
    if args.release_dir is not None:
        errors.extend(audit_release(args.release_dir.resolve()))
    if errors:
        for error in errors:
            print(f"ERROR: {error}", file=sys.stderr)
        return 1
    print("Project Atlas self-audit passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
