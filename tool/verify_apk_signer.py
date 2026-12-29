"""Validate an apksigner --verbose --print-certs report, with no signer drift."""

import argparse
import pathlib
import re
import sys

_COUNT = re.compile(r"Number of signers:\s*([0-9]+)")
_HEX = re.compile(r"[0-9a-f]{64}")
_OLD = re.compile(r"Signer #1 certificate SHA-256 digest:\s*([0-9A-Fa-f]{64})")
_SCHEME = re.compile(
    r"V(?:2(?:\.0)?|3(?:\.[01])?) Signer(?: #1)?: certificate SHA-256 digest:\s*"
    r"([0-9A-Fa-f]{64})"
)
_SIGNER_DIGEST = re.compile(
    r"(?:Signer #[0-9]+|V[0-9]+(?:\.[0-9]+)? Signer(?: #[0-9]+)?):? "
    r"certificate SHA-256 digest:.*"
)


def verified_fingerprint(report: str, expected: str | None = None) -> str:
    """Return the one confirmed cert digest; reject unknown/ambiguous identities."""
    counts = []
    digests = set()
    for raw in report.splitlines():
        line = raw.strip()
        if line.startswith("Number of signers:"):
            count = _COUNT.fullmatch(line)
            if count is None:
                raise ValueError("Malformed signer count")
            counts.append(int(count.group(1)))
        elif match := _OLD.fullmatch(line) or _SCHEME.fullmatch(line):
            digests.add(match.group(1).lower())
        elif _SIGNER_DIGEST.fullmatch(line):
            raise ValueError("Unexpected signer or certificate digest format")

    if counts != [1]:
        raise ValueError("APK must report exactly one signer")
    if len(digests) != 1:
        raise ValueError("APK must report exactly one unique signer SHA-256 digest")
    actual = next(iter(digests))
    if expected is not None:
        if not _HEX.fullmatch(expected):
            raise ValueError("Expected certificate must be 64 lowercase hexadecimal characters")
        if actual != expected:
            raise ValueError("APK certificate does not match the pinned owner signing key")
    return actual


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("report", type=pathlib.Path)
    parser.add_argument("--expected")
    args = parser.parse_args()
    try:
        print(verified_fingerprint(args.report.read_text(encoding="utf-8"), args.expected))
    except (OSError, UnicodeError, ValueError) as exc:
        print(f"APK signer verification failed: {exc}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
