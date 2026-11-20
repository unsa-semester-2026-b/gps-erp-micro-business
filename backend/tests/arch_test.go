package tests

import (
	"go/parser"
	"go/token"
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestHexagonalArchitectureBoundaries(t *testing.T) {
	base := filepath.Join("..", "internal")
	fset := token.NewFileSet()

	checkLayer := func(layer string, forbidden []string) {
		dir := filepath.Join(base, layer)
		err := filepath.WalkDir(dir, func(path string, d os.DirEntry, err error) error {
			if err != nil || d.IsDir() || !strings.HasSuffix(path, ".go") {
				return err
			}
			f, parseErr := parser.ParseFile(fset, path, nil, parser.ImportsOnly)
			if parseErr != nil {
				t.Fatalf("parse %s: %v", path, parseErr)
			}
			for _, imp := range f.Imports {
				val := strings.Trim(imp.Path.Value, `"`)
				for _, bad := range forbidden {
					if strings.Contains(val, "/internal/"+bad) {
						t.Errorf("Hexagonal violation: %s imports forbidden layer %s (%s)", path, bad, val)
					}
				}
			}
			return nil
		})
		if err != nil {
			t.Fatalf("walk %s: %v", dir, err)
		}
	}

	checkLayer("domain", []string{"application", "infrastructure", "app"})
	checkLayer("application", []string{"infrastructure", "app"})
}
