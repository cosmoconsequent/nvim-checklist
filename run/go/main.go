// Debug/test fixture: dap-go launch, neotest-golang table tests.
package main

import (
	"fmt"
	"strings"
)

// Reverse returns s with its runes in reverse order.
func Reverse(s string) string {
	runes := []rune(s)
	for i, j := 0, len(runes)-1; i < j; i, j = i+1, j-1 {
		runes[i], runes[j] = runes[j], runes[i]
	}
	return string(runes)
}

// IsPalindrome reports whether s reads the same backwards, ignoring case.
func IsPalindrome(s string) bool {
	lower := strings.ToLower(s)
	return lower == Reverse(lower)
}

func main() {
	for _, word := range []string{"Level", "neovim", "héh"} {
		fmt.Printf("%-8s reversed=%-8s palindrome=%v\n", word, Reverse(word), IsPalindrome(word))
	}
}
