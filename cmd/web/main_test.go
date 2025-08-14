package main

import (
	"testing"
)

func TestLogic(t *testing.T) {
	if got := health(); got != "ok" {
		t.Fatalf("health expected %q, got %q", "ok", got)
	}
	if got := greeting(); got != "Hello from Nix + Go!" {
		t.Fatalf("greeting expected %q, got %q", "Hello from Nix + Go!", got)
	}
}
