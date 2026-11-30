package main

import "testing"

func TestReverse(t *testing.T) {
	tests := []struct {
		name, in, want string
	}{
		{"empty", "", ""},
		{"ascii", "abc", "cba"},
		{"unicode", "héh", "héh"},
	}
	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			if got := Reverse(tt.in); got != tt.want {
				t.Errorf("Reverse(%q) = %q, want %q", tt.in, got, tt.want)
			}
		})
	}
}

func TestIsPalindrome(t *testing.T) {
	if !IsPalindrome("Level") {
		t.Error("Level should be a palindrome")
	}
	if IsPalindrome("neovim") {
		t.Error("neovim should not be a palindrome")
	}
}
