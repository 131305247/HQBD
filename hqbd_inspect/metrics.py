"""BLEU / ROUGE-2 matching CVDP's ``src/subjective.py``.

``nltk`` is not installed on this host, so BLEU-2 is implemented directly:
clipped n-gram precision with the standard brevity penalty and uniform
weights.  ROUGE is the n-gram recall used by CVDP.
"""

from __future__ import annotations

import math
import re
from collections import Counter


def _ngrams(tokens: list[str], n: int) -> Counter[tuple[str, ...]]:
    return Counter(tuple(tokens[i : i + n]) for i in range(len(tokens) - n + 1))


def bleu(candidate: str, reference: str, n: int = 2) -> float:
    cand = candidate.split()
    ref = reference.split()
    if not cand or not ref:
        return 0.0
    log_sum = 0.0
    for size in range(1, n + 1):
        c_counts = _ngrams(cand, size)
        r_counts = _ngrams(ref, size)
        overlap = sum(min(count, r_counts[gram]) for gram, count in c_counts.items())
        possible = sum(c_counts.values())
        if possible == 0 or overlap == 0:
            return 0.0
        log_sum += (1.0 / n) * math.log(overlap / possible)
    brevity = 1.0 if len(cand) > len(ref) else math.exp(1.0 - len(ref) / len(cand))
    return brevity * math.exp(log_sum)


def _normalised_ngrams(text: str, n: int) -> list[tuple[str, ...]]:
    text = re.sub(r"[^\w\s]", "", text.lower())
    words = text.split()
    return [tuple(words[i : i + n]) for i in range(len(words) - n + 1)]


def rouge(candidate: str, reference: str, n: int = 2) -> float:
    ref_grams = _normalised_ngrams(reference, n)
    if not ref_grams:
        return 0.0
    cand_grams = set(_normalised_ngrams(candidate, n))
    matches = len(cand_grams & set(ref_grams))
    return matches / len(ref_grams)
