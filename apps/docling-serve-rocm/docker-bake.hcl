target "docker-metadata-action" {}

variable "APP" {
  default = "docling-serve-rocm"
}

variable "VERSION" {
  // renovate: datasource=github-releases depName=docling-project/docling-serve
  default = "1.26.0"
}

variable "SOURCE" {
  default = "https://github.com/docling-project/docling-serve"
}

group "default" {
  targets = ["image-local"]
}

target "image" {
  inherits = ["docker-metadata-action"]
  args = {
    VERSION = "${VERSION}"
  }
  labels = {
    "org.opencontainers.image.source" = "${SOURCE}"
  }
}

target "image-local" {
  inherits = ["image"]
  output = ["type=docker"]
  tags = ["${APP}:${VERSION}"]
}

target "image-all" {
  inherits = ["image"]
  // ROCm PyTorch wheels are linux/amd64 only.
  platforms = [
    "linux/amd64"
  ]
}
