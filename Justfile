[group("test")]
clean-test-projects:
    rm -rf test

[group("test")]
create-test-projects: clean-test-projects
    #!/usr/bin/env bash

    set -eaux

    mkdir -p test

    # All features enabled.
    WORKSPACE="test/all-features"
    FIRMWARE="$WORKSPACE/firmware"
    mkdir -p "$WORKSPACE"
    copier copy . "$FIRMWARE" --trust \
        --data description="Tests my template" \
        --data project_name=all-features \
        --data zephyr_board="nucleo_l476rg" \
        --data use_github_workflow=true \
        --data use_nix_flake=true

    # No optional features enabled, except for the Nix flake: the tools it provides
    # may not be installed on this machine.  The CI tests the setup without it.
    WORKSPACE="test/minimal-features"
    FIRMWARE="$WORKSPACE/firmware"
    mkdir -p "$WORKSPACE"
    copier copy . "$FIRMWARE" --trust \
        --data description="Tests my template" \
        --data project_name=minimal-features \
        --data zephyr_board="nucleo_l476rg" \
        --data use_github_workflow=false \
        --data use_nix_flake=true

    for p in test/*/firmware ; do
        echo "+---------------------------------------"
        echo "| Setting up environment in $p ..."
        echo "+---------------------------------------"
        direnv allow "$p"
        just --justfile "$p/Justfile" new-app blinky
        just --justfile "$p/Justfile" new-app second
        just --justfile "$p/Justfile" setup
        echo "----------------------------------------"
    done

[group("test")]
run-test-project-builds:
    #!/usr/bin/env bash
    set -eu

    for p in test/*/firmware ; do
        echo "+---------------------------------------"
        echo "| Building the apps in $p ..."
        echo "+---------------------------------------"
        just --justfile "$p/Justfile" build-app blinky
        just --justfile "$p/Justfile" build-all
        echo "----------------------------------------"
    done

[group("test")]
run-test-project-updates:
    #!/usr/bin/env bash
    set -eu

    for p in test/*/firmware ; do
        echo "+---------------------------------------"
        echo "| Updating a copy of $p ..."
        echo "+---------------------------------------"
        ./scripts/test-update.sh "$p"
        echo "----------------------------------------"
    done


[group("test")]
run-all-tests: \
        clean-test-projects \
        create-test-projects \
        run-test-project-builds \
        run-test-project-updates
