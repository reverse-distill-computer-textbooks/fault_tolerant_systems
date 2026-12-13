"""Enumerate importance-sampling moments for a toy majority voter."""
import math


def moments(p, q):
    """Return mean and per-trial variance over all eight fault masks."""
    if not (1e-6 <= p <= 1 - 1e-6 and 1e-6 <= q <= 1 - 1e-6):
        raise ValueError("rates must be in [1e-6, 1 - 1e-6]")
    outcomes = []
    for mask in range(8):
        k = mask.bit_count()
        proposal = q**k * (1 - q)**(3 - k)
        target = p**k * (1 - p)**(3 - k)
        score = target / proposal if k >= 2 else 0.0
        outcomes.append((proposal, score))
    mean = sum(prob * score for prob, score in outcomes)
    variance = sum(prob * (score - mean)**2 for prob, score in outcomes)
    return mean, variance


def demo():
    p, q = 0.001, 0.5
    mean, shifted = moments(p, q)
    _, naive = moments(p, p)
    print(f"failure_probability={mean:.9f}")
    print(f"variance_ratio={naive / shifted:.2f}")
    zero = math.exp(100_000 * math.log1p(-mean))
    print(f"naive_zero_hit_chance_100000={zero:.6f}")


if __name__ == "__main__":
    demo()
