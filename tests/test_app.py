"""Run inside the application image using python - < tests/test_app.py."""
import unittest

from app import health, predict


class PredictionTests(unittest.TestCase):
    def test_prediction_examples(self):
        for given, expected in [(21, 42), (0, 0), (-3, -6)]:
            with self.subTest(given=given):
                self.assertEqual(predict(given), {"prediction": expected})

    def test_health_response(self):
        self.assertEqual(health(), {"status": "ok"})


if __name__ == "__main__":
    unittest.main()
