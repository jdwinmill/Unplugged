#!/usr/bin/env python3
"""
Validate and combine song batch files into a single songs.json.
Checks: valid chords, no duplicate IDs, required fields, structure consistency.
"""

import json
import os
import sys
from collections import Counter

BATCHES_DIR = "batches"
OUTPUT_FILE = "songs.json"
VALID_CHORDS_FILE = "valid_chords.json"

REQUIRED_FIELDS = ["id", "title", "artist", "year", "genre", "subgenre", "difficulty",
                   "tags", "capo", "key", "bpm", "timeSignature", "sections",
                   "fullProgression", "songStructure"]

VALID_GENRES = {"rock", "pop", "folk", "country", "blues", "jazz", "r&b", "soul",
                "reggae", "punk", "metal", "indie", "worship", "latin", "classical",
                "hip-hop", "electronic", "world", "other"}

VALID_DIFFICULTIES = {"beginner", "intermediate", "advanced"}

VALID_SECTION_NAMES = {"Intro", "Verse", "Pre-Chorus", "Chorus", "Bridge", "Outro",
                       "Solo", "Interlude", "Instrumental", "Refrain", "Hook", "Breakdown",
                       "Verse 1", "Verse 2", "Verse 3", "Verse 4",
                       "Chorus 1", "Chorus 2", "Post-Chorus", "Tag", "Coda", "Riff",
                       "Turnaround", "Ending"}


def load_valid_chords():
    with open(VALID_CHORDS_FILE, "r") as f:
        return set(json.load(f))


def load_batch_files():
    all_songs = []
    batch_files = sorted([f for f in os.listdir(BATCHES_DIR) if f.endswith(".json")])
    for bf in batch_files:
        filepath = os.path.join(BATCHES_DIR, bf)
        try:
            with open(filepath, "r") as f:
                songs = json.load(f)
                if isinstance(songs, list):
                    all_songs.extend(songs)
                    print(f"  Loaded {len(songs)} songs from {bf}")
                else:
                    print(f"  WARNING: {bf} is not a JSON array, skipping")
        except json.JSONDecodeError as e:
            print(f"  ERROR: {bf} has invalid JSON: {e}")
    return all_songs


def validate_songs(songs, valid_chords):
    errors = []
    warnings = []
    seen_ids = Counter()

    for i, song in enumerate(songs):
        prefix = f"Song #{i+1}"
        if "id" in song:
            prefix = f"Song '{song['id']}'"
            seen_ids[song["id"]] += 1

        # Check required fields
        for field in REQUIRED_FIELDS:
            if field not in song:
                errors.append(f"{prefix}: missing required field '{field}'")

        # Validate genre
        if "genre" in song and song["genre"] not in VALID_GENRES:
            warnings.append(f"{prefix}: unknown genre '{song['genre']}'")

        # Validate difficulty
        if "difficulty" in song and song["difficulty"] not in VALID_DIFFICULTIES:
            errors.append(f"{prefix}: invalid difficulty '{song['difficulty']}'")

        # Validate year
        if "year" in song:
            if not isinstance(song["year"], int) or song["year"] < 1500 or song["year"] > 2026:
                warnings.append(f"{prefix}: unusual year {song.get('year')}")

        # Validate capo
        if "capo" in song:
            if not isinstance(song["capo"], int) or song["capo"] < 0 or song["capo"] > 12:
                errors.append(f"{prefix}: invalid capo {song.get('capo')}")

        # Validate BPM
        if "bpm" in song:
            if not isinstance(song["bpm"], (int, float)) or song["bpm"] < 30 or song["bpm"] > 300:
                warnings.append(f"{prefix}: unusual bpm {song.get('bpm')}")

        # Validate tags
        if "tags" in song:
            if not isinstance(song["tags"], list) or len(song["tags"]) < 1:
                warnings.append(f"{prefix}: tags should be a non-empty array")

        # Validate sections (dict format: {"verse": ["C", "G", ...], ...})
        if "sections" in song:
            sections = song["sections"]
            if isinstance(sections, dict):
                section_names = set(sections.keys())
                for sec_name, chords in sections.items():
                    if isinstance(chords, list):
                        for chord in chords:
                            if chord not in valid_chords:
                                errors.append(f"{prefix}: invalid chord '{chord}' in section '{sec_name}'")
                    else:
                        errors.append(f"{prefix}: section '{sec_name}' chords should be an array")

                # Validate songStructure references existing sections
                if "songStructure" in song:
                    for sec_name in song["songStructure"]:
                        if sec_name not in section_names:
                            errors.append(f"{prefix}: songStructure references unknown section '{sec_name}'")
            else:
                errors.append(f"{prefix}: sections should be a dict")

        # Validate fullProgression chords
        if "fullProgression" in song and isinstance(song["fullProgression"], list):
            for chord in song["fullProgression"]:
                if chord not in valid_chords:
                    errors.append(f"{prefix}: invalid chord '{chord}' in fullProgression")
            if len(song["fullProgression"]) < 2:
                warnings.append(f"{prefix}: fullProgression seems too short ({len(song['fullProgression'])} chords)")

    # Check duplicate IDs
    for song_id, count in seen_ids.items():
        if count > 1:
            errors.append(f"Duplicate ID: '{song_id}' appears {count} times")

    return errors, warnings


def fix_duplicate_ids(songs):
    """Append numbers to duplicate IDs."""
    seen = Counter()
    for song in songs:
        sid = song.get("id", "unknown")
        seen[sid] += 1
        if seen[sid] > 1:
            song["id"] = f"{sid}-{seen[sid]}"
    return songs


def main():
    print("=== Song Database Validator & Combiner ===\n")

    # Load valid chords
    print("Loading valid chords...")
    valid_chords = load_valid_chords()
    print(f"  {len(valid_chords)} valid chord names loaded\n")

    # Load batch files
    print("Loading batch files...")
    songs = load_batch_files()
    print(f"\n  Total songs loaded: {len(songs)}\n")

    if not songs:
        print("No songs found. Exiting.")
        sys.exit(1)

    # Genre distribution
    print("Genre distribution:")
    genre_counts = Counter(s.get("genre", "unknown") for s in songs)
    for genre, count in sorted(genre_counts.items(), key=lambda x: -x[1]):
        print(f"  {genre}: {count}")

    # Difficulty distribution
    print("\nDifficulty distribution:")
    diff_counts = Counter(s.get("difficulty", "unknown") for s in songs)
    for diff, count in sorted(diff_counts.items()):
        print(f"  {diff}: {count}")

    print()

    # Normalize sections format: convert array [{name, chords}] to dict {name: chords}
    print("Normalizing sections format...")
    sections_fixed = 0
    for song in songs:
        if "sections" in song and isinstance(song["sections"], list):
            new_sections = {}
            for sec in song["sections"]:
                if isinstance(sec, dict) and "name" in sec and "chords" in sec:
                    name = sec["name"].lower().replace(" ", "_").replace("-", "_")
                    new_sections[name] = sec["chords"]
            song["sections"] = new_sections
            # Also normalize songStructure to match
            if "songStructure" in song:
                song["songStructure"] = [
                    s.lower().replace(" ", "_").replace("-", "_")
                    for s in song["songStructure"]
                ]
            sections_fixed += 1
    print(f"  Converted {sections_fixed} songs from array to dict format\n")

    # Normalize difficulty: "hard" -> "advanced"
    for song in songs:
        if song.get("difficulty") == "hard":
            song["difficulty"] = "advanced"

    # Normalize genres to lowercase
    print("Normalizing genres...")
    genre_map = {
        "alternative": "rock", "indie rock": "indie", "indie pop": "indie",
        "indie folk": "folk", "art pop": "pop", "art rock": "rock",
        "dream pop": "indie", "new wave": "rock", "city pop": "pop",
        "country rock": "country", "progressive rock": "rock",
        "progressive metal": "metal", "trip hop": "electronic",
        "french chanson": "world", "fingerstyle": "other",
        "instrumental": "other", "australian folk": "folk",
        "australian rock": "rock", "children's": "other", "children": "other",
        "funk": "r&b", "soundtrack": "other", "musical theater": "other",
        "flamenco": "world", "italian": "world", "irish": "folk",
        "brazilian": "latin", "african": "world", "bollywood": "world",
        "k-pop": "pop", "anime": "other", "video game": "other",
        "latin pop": "latin",
    }
    normalized = 0
    for song in songs:
        if "genre" in song:
            g = song["genre"].lower().strip()
            if g in genre_map:
                g = genre_map[g]
            song["genre"] = g
            normalized += 1
    print(f"  Normalized {normalized} genres\n")

    # Fix duplicate IDs
    songs = fix_duplicate_ids(songs)

    # Validate
    print("Validating...")
    errors, warnings = validate_songs(songs, valid_chords)

    if warnings:
        print(f"\n  {len(warnings)} warnings:")
        for w in warnings[:50]:
            print(f"    WARNING: {w}")
        if len(warnings) > 50:
            print(f"    ... and {len(warnings) - 50} more warnings")

    if errors:
        print(f"\n  {len(errors)} errors:")
        for e in errors[:100]:
            print(f"    ERROR: {e}")
        if len(errors) > 100:
            print(f"    ... and {len(errors) - 100} more errors")
        print(f"\n  Fix errors before finalizing.")
    else:
        print("  No errors found!")

    # Write combined output
    print(f"\nWriting {len(songs)} songs to {OUTPUT_FILE}...")
    with open(OUTPUT_FILE, "w") as f:
        json.dump(songs, f, indent=2, ensure_ascii=False)

    file_size = os.path.getsize(OUTPUT_FILE)
    print(f"  Done! File size: {file_size / 1024 / 1024:.1f} MB")

    # Summary
    print(f"\n=== Summary ===")
    print(f"  Total songs: {len(songs)}")
    print(f"  Genres: {len(genre_counts)}")
    print(f"  Errors: {len(errors)}")
    print(f"  Warnings: {len(warnings)}")

    return 0 if not errors else 1


if __name__ == "__main__":
    sys.exit(main())
