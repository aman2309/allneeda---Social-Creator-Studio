#!/usr/bin/env python3
"""
Comprehensive script to find and delete unused assets in Flutter project.
Checks both Dart code references and pubspec.yaml entries.
Usage: python scripts/delete_unused_assets.py [--dry-run]
"""

import os
import re
import sys
import argparse
from pathlib import Path
from typing import Set, List, Tuple

def get_all_asset_files() -> Set[str]:
    """Get all asset files from the assets directory."""
    assets_dir = Path("assets")
    asset_files = set()
    
    if not assets_dir.exists():
        return asset_files
    
    for file_path in assets_dir.rglob("*"):
        if file_path.is_file():
            # Convert to forward slashes and normalize path
            relative_path = str(file_path).replace("\\", "/")
            asset_files.add(relative_path)
    
    return asset_files

def extract_asset_references_from_dart() -> Set[str]:
    """Extract all asset references from Dart files."""
    lib_dir = Path("lib")
    referenced_assets = set()
    
    # Patterns to match asset references
    patterns = [
        r"'assets/[^']+'",
        r'"assets/[^"]+"',
        r"`assets/[^`]+`",
    ]
    
    if not lib_dir.exists():
        return referenced_assets
    
    for dart_file in lib_dir.rglob("*.dart"):
        try:
            with open(dart_file, "r", encoding="utf-8") as f:
                content = f.read()
                
                for pattern in patterns:
                    matches = re.findall(pattern, content)
                    for match in matches:
                        # Remove quotes
                        asset_path = match.strip("'\"`")
                        referenced_assets.add(asset_path)
        except Exception as e:
            print(f"Warning: Error reading {dart_file}: {e}")
    
    return referenced_assets

def extract_asset_references_from_pubspec() -> Set[str]:
    """Extract asset references from pubspec.yaml."""
    pubspec_file = Path("pubspec.yaml")
    referenced_assets = set()
    
    if not pubspec_file.exists():
        return referenced_assets
    
    try:
        with open(pubspec_file, "r", encoding="utf-8") as f:
            content = f.read()
            
            # Find assets section
            assets_match = re.search(r'assets:\s*\n((?:\s+-\s+.*\n?)+)', content)
            if assets_match:
                assets_section = assets_match.group(1)
                # Extract individual asset paths
                asset_lines = re.findall(r'-\s+(assets/[^\n]+)', assets_section)
                for asset_path in asset_lines:
                    asset_path = asset_path.strip()
                    # If it's a directory, we'll check all files in it
                    if asset_path.endswith('/'):
                        referenced_assets.add(asset_path.rstrip('/'))
                    else:
                        referenced_assets.add(asset_path)
    except Exception as e:
        print(f"Warning: Error reading pubspec.yaml: {e}")
    
    return referenced_assets

def is_asset_referenced(asset_path: str, referenced_assets: Set[str], pubspec_assets: Set[str]) -> bool:
    """Check if an asset is referenced in code or pubspec.yaml."""
    asset_normalized = asset_path.replace("\\", "/")
    
    # Check exact match in Dart code
    if asset_normalized in referenced_assets:
        return True
    
    # Check if any referenced asset contains this asset path or vice versa
    for ref in referenced_assets:
        if asset_normalized in ref or ref in asset_normalized:
            return True
    
    # Check if asset is in a directory listed in pubspec.yaml
    for pubspec_asset in pubspec_assets:
        if asset_normalized.startswith(pubspec_asset) or pubspec_asset in asset_normalized:
            return True
    
    return False

def find_unused_assets() -> Tuple[Set[str], Set[str], Set[str]]:
    """Find unused assets."""
    print("Finding unused assets...")
    print("=" * 60)
    
    # Get all asset files
    all_assets = get_all_asset_files()
    print(f"Total assets found: {len(all_assets)}")
    
    # Get referenced assets from Dart code
    dart_referenced = extract_asset_references_from_dart()
    print(f"Referenced in Dart code: {len(dart_referenced)}")
    
    # Get referenced assets from pubspec.yaml
    pubspec_referenced = extract_asset_references_from_pubspec()
    print(f"Referenced in pubspec.yaml: {len(pubspec_referenced)}")
    
    # Combine all referenced assets
    all_referenced = dart_referenced | pubspec_referenced
    
    # Find unused assets
    unused_assets = set()
    for asset in all_assets:
        if not is_asset_referenced(asset, dart_referenced, pubspec_referenced):
            unused_assets.add(asset)
    
    print(f"\nUnused assets: {len(unused_assets)}")
    print("=" * 60)
    
    return unused_assets, dart_referenced, pubspec_referenced

def delete_assets(unused_assets: Set[str], dry_run: bool = False) -> Tuple[int, int, int]:
    """Delete unused assets."""
    deleted_count = 0
    not_found_count = 0
    error_count = 0
    
    if not unused_assets:
        print("\nNo unused assets to delete!")
        return deleted_count, not_found_count, error_count
    
    print(f"\n{'[DRY RUN] ' if dry_run else ''}Deleting {len(unused_assets)} unused assets...")
    print("=" * 60)
    
    for asset_path in sorted(unused_assets):
        asset_file = Path(asset_path)
        
        if asset_file.exists():
            try:
                if not dry_run:
                    asset_file.unlink()
                print(f"{'[DRY RUN] ' if dry_run else ''}[OK] Deleted: {asset_path}")
                deleted_count += 1
            except Exception as e:
                print(f"[ERROR] Error deleting {asset_path}: {e}")
                error_count += 1
        else:
            print(f"[WARN] Not found: {asset_path}")
            not_found_count += 1
    
    # Clean up empty directories
    if not dry_run:
        print("\nCleaning up empty directories...")
        assets_dir = Path("assets")
        if assets_dir.exists():
            for dir_path in sorted(assets_dir.rglob("*"), reverse=True):
                if dir_path.is_dir():
                    try:
                        if not any(dir_path.iterdir()):
                            dir_path.rmdir()
                            print(f"  Removed empty directory: {dir_path}")
                    except Exception:
                        pass  # Directory not empty or other error
    
    return deleted_count, not_found_count, error_count

def main():
    parser = argparse.ArgumentParser(description="Find and delete unused assets in Flutter project")
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Show what would be deleted without actually deleting"
    )
    args = parser.parse_args()
    
    # Find unused assets
    unused_assets, dart_referenced, pubspec_referenced = find_unused_assets()
    
    if unused_assets:
        print("\nUnused asset files:")
        for asset in sorted(unused_assets):
            print(f"  {asset}")
        
        # Delete assets
        deleted_count, not_found_count, error_count = delete_assets(unused_assets, args.dry_run)
        
        print("\n" + "=" * 60)
        print("Summary:")
        print(f"  Deleted: {deleted_count}")
        print(f"  Not found: {not_found_count}")
        print(f"  Errors: {error_count}")
        if args.dry_run:
            print("\nThis was a dry run. Use without --dry-run to actually delete files.")
    else:
        print("\nNo unused assets found!")
    
    return 0

if __name__ == "__main__":
    sys.exit(main())
