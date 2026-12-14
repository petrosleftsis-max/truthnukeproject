"""Exercise the local backup with synthetic bytes only. Run py -3 -I -B tests/artist_backup_test.py."""
from pathlib import Path
import runpy
import tempfile
import unittest

snapshot = runpy.run_path(str(Path(__file__).resolve().parents[1] / "tools" / "save_artist_work.py"))["snapshot"]


class BackupTest(unittest.TestCase):
    def test_batch(self):
        with tempfile.TemporaryDirectory() as root:
            batch = Path(root) / "artist [batch]"
            target = Path(root) / "archive"
            frame = Path("walk") / "frame [1].bin"
            (batch / frame).parent.mkdir(parents=True)
            (batch / frame).write_bytes(b"\0\xff")
            (batch / "extra.bin").write_bytes(b"second file")
            one = snapshot(batch, target)
            (batch / frame).write_bytes(b"revision")
            two = snapshot(batch, target)
            self.assertNotEqual(one, two)
            self.assertEqual((one / "Files" / frame).read_bytes(), b"\0\xff")
            self.assertEqual((two / "Files" / frame).read_bytes(), b"revision")
            self.assertEqual((batch / frame).read_bytes(), b"revision")
            self.assertIn("Verified 2 files", (one / "VERIFIED.txt").read_text(encoding="utf-8"))
            self.assertEqual(len((two / "SHA256SUMS").read_text(encoding="utf-8").splitlines()), 2)
            with self.assertRaises(ValueError):
                snapshot(batch, batch / "nested")


if __name__ == "__main__":
    unittest.main()
