import unittest
import json
from draw_feed.refresh import TARGET, merge, dt, ET, national


class History(unittest.TestCase):
    def setUp(self):
        self.key = 'National:powerball'
        self.now = dt.datetime(2026,1,7,23,30,tzinfo=ET)
        self.rows = json.loads(TARGET.read_bytes())[self.key][:3]

    def test_append_and_overlap(self):
        self.assertEqual(merge(self.key,self.rows[:2],self.rows[1:],self.now),self.rows)

    def test_reject_gap_duplicates_change_or_invalid_ball(self):
        for batch in ([self.rows[2]], self.rows * 2, [[self.rows[0][0],[1,1,1,1,1],[5],'https://invalid']],
                      [[self.rows[0][0],self.rows[0][1],[27],'https://invalid']],
                      [[self.rows[0][0],[1,2,3,4,5],[1],'https://invalid']]):
            with self.assertRaises(ValueError):
                merge(self.key,self.rows[:1],batch,self.now)

    def test_reject_early(self):
        with self.assertRaises(ValueError):
            merge(self.key,[],self.rows,self.now.replace(hour=21))

    def test_require_mega_ball(self):
        with self.assertRaises(KeyError):
            national('National:mega-millions','[{"draw_date":"2026-01-02","winning_numbers":"1 2 3 4 5"}]')
