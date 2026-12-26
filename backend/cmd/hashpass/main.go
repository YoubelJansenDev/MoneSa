package main

import (
	"bufio"
	"flag"
	"fmt"
	"os"
	"strings"

	"monesa/backend/internal/security"
)

func main() {
	pwFlag := flag.String("password", "", "Password to hash with Argon2id (leave empty to enter interactively)")
	flag.Parse()

	pw := *pwFlag
	if pw == "" {
		fmt.Print("Masukkan password untuk akun YoubelMonesa: ")
		reader := bufio.NewReader(os.Stdin)
		line, err := reader.ReadString('\n')
		if err != nil {
			fmt.Fprintf(os.Stderr, "gagal membaca input: %v\n", err)
			os.Exit(1)
		}
		pw = strings.TrimSpace(line)
	}

	if len(pw) < 4 {
		fmt.Fprintln(os.Stderr, "password minimal 4 karakter")
		os.Exit(1)
	}

	hash, err := security.HashPassword(pw)
	if err != nil {
		fmt.Fprintf(os.Stderr, "gagal membuat hash Argon2id: %v\n", err)
		os.Exit(1)
	}

	fmt.Println(hash)
}
