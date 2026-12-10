package main

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

// Every output name, because `x theme` is only correct for a target that is
// also an output: it feeds the flipped name straight back to `--flake .#<name>`.
var targets = []string{
	"laptop-black",
	"laptop-white",
	"desktop-black",
	"desktop-white",
	"laptop-i3",
	"desktop-i3",
}

func TestFlip(t *testing.T) {
	cases := map[string]string{
		"laptop-black":  "laptop-white",
		"laptop-white":  "laptop-black",
		"desktop-black": "desktop-white",
		"desktop-white": "desktop-black",
		"laptop-i3":     "laptop-i3",
		"desktop-i3":    "desktop-i3",
	}

	for target, want := range cases {
		if got := flip(target); got != want {
			t.Errorf("flip(%q) = %q, want %q", target, got, want)
		}
	}
}

func TestFlipIsInvolutive(t *testing.T) {
	for _, target := range targets {
		if back := flip(flip(target)); back != target {
			t.Errorf("flip(flip(%q)) = %q, want %q", target, back, target)
		}
	}
}

func TestGC(t *testing.T) {
	dir := t.TempDir()
	output := filepath.Join(dir, "args")
	stub := "#!/bin/sh\nprintf '%s\\n' \"$@\" > \"$X_TEST_ARGS\"\n"
	if err := os.WriteFile(filepath.Join(dir, "sudo"), []byte(stub), 0755); err != nil {
		t.Fatal(err)
	}
	t.Setenv("PATH", dir)
	t.Setenv("X_TEST_ARGS", output)
	oldArgs := os.Args
	t.Cleanup(func() { os.Args = oldArgs })

	for _, tc := range []struct {
		args []string
		want string
	}{
		{[]string{"x", "gc"}, "-n\nnix\nstore\ngc\n"},
		{[]string{"x", "gc", "--delete-old"}, "-n\nnix-collect-garbage\n--delete-old\n"},
	} {
		os.Args = tc.args
		main()
		if got, err := os.ReadFile(output); err != nil || string(got) != tc.want {
			t.Fatalf("%v: got %q (%v), want %q", tc.args, got, err, tc.want)
		}
	}
}

func TestRebuildLimits(t *testing.T) {
	dir := t.TempDir()
	output := filepath.Join(dir, "args")
	stub := "#!/bin/sh\nprintf '%s\\n' \"$@\" > \"$X_TEST_ARGS\"\n"
	if err := os.WriteFile(filepath.Join(dir, "systemd-run"), []byte(stub), 0755); err != nil {
		t.Fatal(err)
	}
	t.Setenv("PATH", dir)
	t.Setenv("X_TEST_ARGS", output)
	for _, action := range []string{"build", "switch"} {
		for _, target := range targets {
			rebuild(action, target)
			got, err := os.ReadFile(output)
			if err != nil {
				t.Fatal(err)
			}
			want := []string{
				"--user", "--unit=x-rebuild", "--collect", "--wait", "--pipe",
				"--property=MemoryHigh=4G", "--property=MemoryMax=6G",
				"sudo", "-n", "nixos-rebuild", action,
				"--max-jobs", "1", "--cores", "2", "--flake", DOTFILES_PATH + "#" + target,
			}
			if string(got) != strings.Join(want, "\n")+"\n" {
				t.Fatalf("%s %s: unexpected command: %s", action, target, got)
			}
		}
	}
}
