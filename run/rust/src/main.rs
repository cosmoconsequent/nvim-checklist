use std::env;

fn main() {
    let text = env::args().skip(1).collect::<Vec<_>>().join(" ");
    let count = run_rust::word_count(&text);
    match run_rust::longest_word(&text) {
        Some(word) => println!("{count} words, longest: {word}"),
        None => println!("no words"),
    }
}
