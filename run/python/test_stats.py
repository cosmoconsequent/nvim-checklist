import pytest

from stats import summarize


def test_summarize():
    result = summarize([1.0, 2.0, 3.0])
    assert result["mean"] == 2.0
    assert result["median"] == 2.0


def test_empty_raises():
    with pytest.raises(ValueError):
        summarize([])
