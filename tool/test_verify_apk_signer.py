"""Regression fixtures for legacy and modern Android Build Tools reports."""

import unittest

from verify_apk_signer import verified_fingerprint

PIN = "95bb53467860030731fd5531611e8fd9cca8e4555b61d86aa922a15db702c628"
OTHER = "a" * 64

LEGACY = f"""
Verifies
Verified using v2 scheme (APK Signature Scheme v2): true
Number of signers: 1
Signer #1 certificate DN: CN=Kingdom Quest
Signer #1 certificate SHA-256 digest: {PIN}
"""

MODERN = f"""
Verifies
Verified using v2 scheme (APK Signature Scheme v2): true
Verified using v3 scheme (APK Signature Scheme v3): true
Number of signers: 1
V2 Signer: certificate DN: CN=Kingdom Quest
V2 Signer: certificate SHA-256 digest: {PIN}
V3.0 Signer: certificate SHA-256 digest: {PIN}
V3.1 Signer: certificate SHA-256 digest: {PIN}
"""


class VerifyApkSignerTest(unittest.TestCase):
    def test_legacy(self):
        self.assertEqual(verified_fingerprint(LEGACY, PIN), PIN)

    def test_modern_duplicate_scheme_digests(self):
        self.assertEqual(verified_fingerprint(MODERN, PIN), PIN)

    def test_test_build_has_one_signer_without_owner_pin(self):
        self.assertEqual(verified_fingerprint(LEGACY.replace(PIN, OTHER)), OTHER)

    def test_wrong_pin(self):
        with self.assertRaisesRegex(ValueError, "does not match"):
            verified_fingerprint(MODERN, OTHER)

    def test_multiple_signers(self):
        with self.assertRaisesRegex(ValueError, "exactly one signer"):
            verified_fingerprint(LEGACY.replace("signers: 1", "signers: 2"), PIN)

    def test_multiple_certificates_even_with_count_one(self):
        with self.assertRaisesRegex(ValueError, "unique signer"):
            verified_fingerprint(MODERN.replace(f"V3.0 Signer: certificate SHA-256 digest: {PIN}",
                                               f"V3.0 Signer: certificate SHA-256 digest: {OTHER}"), PIN)

    def test_unexpected_signer_index(self):
        with self.assertRaisesRegex(ValueError, "Unexpected signer"):
            verified_fingerprint(LEGACY + f"Signer #2 certificate SHA-256 digest: {PIN}\n", PIN)

    def test_missing_count_or_digest(self):
        with self.assertRaises(ValueError):
            verified_fingerprint(LEGACY.replace("Number of signers: 1", ""), PIN)
        with self.assertRaises(ValueError):
            verified_fingerprint("Number of signers: 1", PIN)

    def test_malformed_or_unknown_digest(self):
        for line in ("V3.0 Signer: certificate SHA-256 digest: malformed",
                     f"V4 Signer: certificate SHA-256 digest: {PIN}"):
            with self.subTest(line=line), self.assertRaisesRegex(ValueError, "Unexpected signer"):
                verified_fingerprint(MODERN + line + "\n", PIN)

    def test_malformed_expected(self):
        with self.assertRaisesRegex(ValueError, "64 lowercase"):
            verified_fingerprint(MODERN, PIN.upper())


if __name__ == "__main__":
    unittest.main()
