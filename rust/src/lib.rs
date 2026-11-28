pub fn add(left: u64, right: u64) -> u64 {
       return left + right;
}

pub fn bad() -> u64 { let s: u64 = "str"; s }

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn it_works() { assert_eq!(add(2, 2), 4); }
}
