import math
import unittest

from rare_event import moments


class RareEventTest(unittest.TestCase):
    def test_grid_matches_closed_form(self):
        for i in range(1, 20):
            p = i / 20
            mean = 3 * p**2 * (1 - p) + p**3
            for j in range(1, 20):
                q = j / 20
                score_two = p**2 * (1 - p) / (q**2 * (1 - q))
                score_three = p**3 / q**3
                variance = (
                    ((1 - q)**3 + 3 * q * (1 - q)**2) * mean**2
                    + 3 * q**2 * (1 - q) * (score_two - mean)**2
                    + q**3 * (score_three - mean)**2
                )
                got_mean, got_var = moments(p, q)
                self.assertTrue(math.isclose(got_mean, mean, rel_tol=1e-12))
                self.assertTrue(math.isclose(got_var, variance, rel_tol=1e-12))

    def test_naive_and_rare_proposal(self):
        for p in (0.001, 0.5, 0.999):
            mean, var = moments(p, p)
            ok_mass = (1 - p)**3 + 3 * p * (1 - p)**2
            self.assertTrue(math.isclose(var, mean * ok_mass, rel_tol=1e-12))
        self.assertGreater(moments(0.001, 0.001)[1] / moments(0.001, 0.5)[1], 200_000)
        for invalid in (0, 1, float("nan"), float("inf")):
            with self.assertRaises(ValueError):
                moments(0.5, invalid)
