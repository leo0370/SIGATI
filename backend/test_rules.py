import unittest
from datetime import datetime, timedelta, timezone
from rules import priority, is_recurrent

class TestRules(unittest.TestCase):
    def test_priority(self):
        self.assertEqual(priority(3, 3), (9, "Crítica"))
        self.assertEqual(priority(3, 2), (6, "Alta"))
        self.assertEqual(priority(1, 3), (3, "Normal"))
    def test_invalid(self):
        with self.assertRaises(ValueError): priority(0, 2)
    def test_recurrence(self):
        now = datetime.now(timezone.utc)
        self.assertTrue(is_recurrent([now, now - timedelta(days=10), now - timedelta(days=29)], now))
        self.assertFalse(is_recurrent([now, now - timedelta(days=31), now - timedelta(days=40)], now))

if __name__ == "__main__": unittest.main()
