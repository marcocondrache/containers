package main

import (
	"testing"

	helpers "github.com/home-operations/containers/tests"
)

func Test(t *testing.T) {
	image := helpers.GetTestImage("ghcr.io/marcocondrache/truenas-mcp:rolling")
	helpers.RequireCommandSucceeds(t, image, nil, "/usr/local/bin/truenas-mcp", "--version")
}
