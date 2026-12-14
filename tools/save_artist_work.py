"""Local artist snapshots. PROPOSAL labels and folder naming. Never decode or edit originals."""
from datetime import datetime
import hashlib
import os
from pathlib import Path
import shutil
import stat
import sys
import uuid

PROJECT = Path(__file__).resolve().parents[1]
BACKUPS = PROJECT.parent / "Messengers of Truth - Art Backups"


def checked(path):
    path = Path(os.path.abspath(path))
    if os.name == "nt":
        import ctypes
        if path.drive.startswith("\\\\") or ctypes.windll.kernel32.GetDriveTypeW(path.anchor) == 4:
            raise ValueError("Choose a local folder.")
    for item in (*reversed(path.parents), path):
        try:
            attributes = item.lstat()
        except FileNotFoundError:
            continue
        if stat.S_ISLNK(attributes.st_mode) or getattr(attributes, "st_file_attributes", 0) & stat.FILE_ATTRIBUTE_REPARSE_POINT:
            raise ValueError(f"Choose a folder without links or junctions. {item}")
    return path


def inventory(folder):
    files = {}
    pending = [folder]
    while pending:
        for path in pending.pop().iterdir():
            checked(path)
            info = path.stat()
            if stat.S_ISDIR(info.st_mode):
                pending.append(path)
            elif stat.S_ISREG(info.st_mode):
                files[path.relative_to(folder)] = (info.st_size, info.st_mtime_ns)
            else:
                raise ValueError(f"Unsupported file. {path}")
    return files


def digest(path):
    result = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            result.update(block)
    return result.hexdigest()


def snapshot(source, destination=BACKUPS):
    source, destination = checked(source), checked(destination)
    if not source.is_dir() or source == source.parent:
        raise ValueError("Choose a folder of artwork.")
    if any(root == destination or root in destination.parents for root in (source, PROJECT)):
        raise ValueError("Choose a backup location outside the project and source folder.")
    files = inventory(source)
    if not files:
        raise ValueError("The folder contains no files.")
    backup = destination / (datetime.now().strftime("%Y-%m-%d_%H-%M-%S_") + uuid.uuid4().hex[:8])
    backup.mkdir(parents=True, exist_ok=False)
    print(f"Saving {len(files)} files to {backup}", flush=True)
    lines = []
    for relative in sorted(files):
        original = source / relative
        target = backup / "Files" / relative
        target.parent.mkdir(parents=True, exist_ok=True)
        with original.open("rb") as src, target.open("xb") as copy:
            shutil.copyfileobj(src, copy, length=1024 * 1024)
        sha = digest(original)
        if sha != digest(target):
            raise OSError(f"Verification failed. {relative}")
        lines.append(f"{sha}  Files/{relative.as_posix()}\n")
    if files != inventory(source):
        raise OSError("The batch changed during backup. Wait until saving finishes and try again.")
    with (backup / "SHA256SUMS").open("x", encoding="utf-8", newline="\n") as sums:
        sums.writelines(lines)
    message = f"Verified {len(files)} files from {source}"
    with (backup / "VERIFIED.txt").open("x", encoding="utf-8", newline="\n") as marker:
        marker.write(message + "\n")
    print(message)
    return backup


if __name__ == "__main__":
    try:
        snapshot(Path(sys.argv[1]) if len(sys.argv) > 1 else PROJECT / "art")
    except (OSError, ValueError) as error:
        sys.exit(str(error))
