// Command ingestd imports a supplier's vehicle feed into PostgreSQL, keeps a trustworthy local
// copy, and reports how fresh and how correct that copy is.
//
// Each milestone adds subcommands; "ingestd help" lists the ones that exist so far.
package main

import (
	"errors"
	"fmt"
	"io"
	"os"
	"runtime/debug"
)

const usage = `ingestd imports a supplier's vehicle feed into PostgreSQL.

Usage:
  ingestd <command>

Commands:
  version   Print the version of this build
  help      Print this help
`

// errUsage marks errors in how ingestd was called. They exit with status 2, like the flag package.
var errUsage = errors.New("usage error")

func main() {
	if err := run(os.Args[1:], os.Stdout); err != nil {
		fmt.Fprintf(os.Stderr, "ingestd: %v\n", err)
		if errors.Is(err, errUsage) {
			fmt.Fprint(os.Stderr, "\n"+usage)
			os.Exit(2)
		}
		os.Exit(1)
	}
}

func run(args []string, stdout io.Writer) error {
	if len(args) == 0 {
		return fmt.Errorf("%w: no command given", errUsage)
	}

	switch args[0] {
	case "version":
		_, err := fmt.Fprintln(stdout, buildVersion())
		return err
	case "help", "-h", "-help", "--help":
		_, err := io.WriteString(stdout, usage)
		return err
	default:
		return fmt.Errorf("%w: unknown command %q", errUsage, args[0])
	}
}

// buildVersion reports the version "go build" stamps from Git (a tag, or a pseudo-version with
// "+dirty" when the working tree has changes) and the Go release that built the binary.
// "go run" and "go test" stamp "(devel)" instead.
func buildVersion() string {
	info, ok := debug.ReadBuildInfo()
	if !ok {
		return "ingestd (unknown version)"
	}
	return fmt.Sprintf("ingestd %s, built with %s", info.Main.Version, info.GoVersion)
}
