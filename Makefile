# Project directories
UBIRAJARA_DIR := ubirajara
CORE_DIR := core
WRAPPER_GODOT_DIR := wrappers/godot

# Build configuration
CARGO := cargo
CARGO_FLAGS_DEV := 
CARGO_FLAGS_RELEASE := --release
CORE_MANIFEST := $(UBIRAJARA_DIR)/$(CORE_DIR)/Cargo.toml
GODOT_MANIFEST := $(UBIRAJARA_DIR)/$(WRAPPER_GODOT_DIR)/Cargo.toml
WIN_TARGET := x86_64-pc-windows-gnu

# Default target
.DEFAULT_GOAL := build-dev

# Phony targets
.PHONY: all clean check test help \
        run-dev run-release \
        build-dev build-release \
        core-run-dev core-run-release \
        core-build-dev core-build-release \
        godot-build-dev godot-build-release \
        godot-build-windows-dev godot-build-windows-release godot-build-windows-all

# Main targets
all: build-release

help:
	@echo "Available targets:"
	@echo "  run-dev              - Run core application in development mode"
	@echo "  run-release          - Run core application in release mode"
	@echo "  build-dev            - Build both core and godot wrapper in dev mode"
	@echo "  build-release        - Build both core and godot wrapper in release mode"
	@echo ""
	@echo "Core targets:"
	@echo "  core-run-dev         - Run core application in development mode"
	@echo "  core-run-release     - Run core application in release mode"
	@echo "  core-build-dev       - Build core application in development mode"
	@echo "  core-build-release   - Build core application in release mode"
	@echo ""
	@echo "Godot wrapper targets:"
	@echo "  godot-build-dev      - Build godot wrapper in development mode"
	@echo "  godot-build-release  - Build godot wrapper in release mode"
	@echo "  godot-build-windows-dev     - Build godot wrapper for Windows (dev)"
	@echo "  godot-build-windows-release - Build godot wrapper for Windows (release)"
	@echo "  godot-build-windows-all     - Build godot wrapper for Windows (both modes)"
	@echo ""
	@echo "Utility targets:"
	@echo "  clean                - Clean all build artifacts"
	@echo "  check                - Check code without building"
	@echo "  test                 - Run tests"
	@echo "  clippy               - Run clippy linter"

# Main run targets
run-dev: core-run-dev

run-release: core-run-release

# Main build targets
build-dev: core-build-dev godot-build-dev

build-release: core-build-release godot-build-release

# Core application targets
core-run-dev:
	@echo "Running core application (development mode)..."
	$(CARGO) run --bin core --manifest-path $(CORE_MANIFEST)

core-run-release:
	@echo "Running core application (release mode)..."
	$(CARGO) run $(CARGO_FLAGS_RELEASE) --bin core --manifest-path $(CORE_MANIFEST)

core-build-dev:
	@echo "Building core application (development mode)..."
	$(CARGO) build --bin core --manifest-path $(CORE_MANIFEST)

core-build-release:
	@echo "Building core application (release mode)..."
	$(CARGO) build $(CARGO_FLAGS_RELEASE) --bin core --manifest-path $(CORE_MANIFEST)

# Godot wrapper targets (native)
godot-build-dev:
	@echo "Building Godot wrapper (development mode)..."
	$(CARGO) build --manifest-path $(GODOT_MANIFEST)

godot-build-release:
	@echo "Building Godot wrapper (release mode)..."
	$(CARGO) build $(CARGO_FLAGS_RELEASE) --manifest-path $(GODOT_MANIFEST)

# Godot wrapper targets (Windows cross-compilation)
godot-build-windows-dev:
	@echo "Building Godot wrapper for Windows (development mode)..."
	$(CARGO) build --target $(WIN_TARGET) --manifest-path $(GODOT_MANIFEST)

godot-build-windows-release:
	@echo "Building Godot wrapper for Windows (release mode)..."
	$(CARGO) build $(CARGO_FLAGS_RELEASE) --target $(WIN_TARGET) --manifest-path $(GODOT_MANIFEST)

godot-build-windows-all: godot-build-windows-dev godot-build-windows-release
	@echo "Built Godot wrapper for Windows in both development and release modes"

# Utility targets
clean:
	@echo "Cleaning build artifacts..."
	$(CARGO) clean --manifest-path $(CORE_MANIFEST)
	$(CARGO) clean --manifest-path $(GODOT_MANIFEST)

check:
	@echo "Checking code..."
	$(CARGO) check --manifest-path $(CORE_MANIFEST)
	$(CARGO) check --manifest-path $(GODOT_MANIFEST)

test:
	@echo "Running tests..."
	$(CARGO) test --manifest-path $(CORE_MANIFEST)
	$(CARGO) test --manifest-path $(GODOT_MANIFEST)

run-clippy:
	@echo "Running clippy linter..."
	$(CARGO) clippy --manifest-path $(CORE_MANIFEST) -- -D warnings
	$(CARGO) clippy --manifest-path $(GODOT_MANIFEST) -- -D warnings

# Advanced targets
build-all: build-release godot-build-windows-all
	@echo "Built all targets"

# Development workflow targets
dev-check: check clippy test
	@echo "Development checks completed"

dev-build: build-dev
	@echo "Development build completed"