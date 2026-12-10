"""Debug/test fixture: debugpy launch via uv, neotest-python."""

import sys
from statistics import mean, median


def summarize(values: list[float]) -> dict[str, float]:
    if not values:
        raise ValueError("no values")

    return {
        "min": min(values),
        "max": max(values),
        "mean": mean(values),
        "median": median(values),
    }


def main() -> None:
    print(f"python: {sys.executable}")
    for name, value in summarize([3.0, 1.0, 4.0, 1.0, 5.0]).items():
        print(f"{name:>6}: {value:.2f}")


if __name__ == "__main__":
    main()
