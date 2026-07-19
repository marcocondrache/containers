package main

import (
	"testing"

	helpers "github.com/marcocondrache/containers/tests"
)

func Test(t *testing.T) {
	image := helpers.GetTestImage("ghcr.io/marcocondrache/docling-serve-rocm:rolling")
	helpers.RequireHTTPEndpoint(t, image, helpers.HTTPTestConfig{Port: "5001", Path: "/health"}, nil)
}
