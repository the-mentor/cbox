# For local builds and CI's smoke job. CI's published images are built from
# images/Dockerfile by image.yml, not by bake. Tags are local names and
# `output = type=docker` loads each image into the local docker, whichever builder is
# active (docker or docker-container driver).
# Run from the repo root: docker buildx bake -f images/docker-bake.hcl [agents]

group "default" {
  targets = ["base", "agents"]
}

group "agents" {
  targets = ["agent-claude", "agent-claude-rust", "agent-codex", "agent-opencode"]
}

target "base" {
  context    = "images"
  dockerfile = "Dockerfile"
  target     = "base"
  tags       = ["cbox-agent-base:dev"]
  output     = ["type=docker"]
}

target "agent" {
  name = "agent-${a}"
  matrix = {
    a = ["claude", "claude-rust", "codex", "opencode"]
  }
  context    = "images"
  dockerfile = "Dockerfile"
  target     = a
  tags       = ["cbox-agent-${a}:dev"]
  output     = ["type=docker"]
}
