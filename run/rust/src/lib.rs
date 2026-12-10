//! Debug/test fixture: `:RustLsp debuggables`, neotest via nextest, a doctest.

/// Counts the words in `text`, split on whitespace.
///
/// ```
/// assert_eq!(run_rust::word_count("a b  c"), 3);
/// ```
pub fn word_count(text: &str) -> usize {
    text.split_whitespace().count()
}

/// Returns the longest word, or `None` for empty input.
pub fn longest_word(text: &str) -> Option<&str> {
    text.split_whitespace().max_by_key(|word| word.len())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn counts_words() {
        assert_eq!(word_count("one two three"), 3);
    }

    #[test]
    fn empty_has_no_longest_word() {
        assert_eq!(longest_word("   "), None);
    }

    #[test]
    fn finds_longest_word() {
        assert_eq!(longest_word("a quick fox"), Some("quick"));
    }
}
