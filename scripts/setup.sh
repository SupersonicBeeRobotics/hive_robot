#!/usr/bin/env bash
# Hive workspace helper, used by the devcontainer and the VS Code tasks.
#
# Sources are the sibling checkouts of this repository ($src). Build products go to
# $HIVE_BUILD_ROOT (default /workspaces), outside the sources. colcon builds only the
# targets below and what they depend on, so unrelated checkouts next to this one are ignored.
set -eo pipefail
distro=${ROS_DISTRO:-lyrical}
source "/opt/ros/$distro/setup.bash"
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
src=$(dirname "$repo")
work=${HIVE_BUILD_ROOT:-/workspaces}

# Top-level packages of a development workspace: robot, simulation and visualization.
targets=(hive_robot hive_simulation hive_viz)

colcon_paths() { colcon list --base-paths "$src" --packages-up-to "${targets[@]}" --paths-only; }

mkdir -p "$work"
cd "$work"
cmd=${1:-build}
shift || true
case "$cmd" in
  import)
    # Clone only the repositories that are missing; existing checkouts are left untouched.
    missing=$(python3 - "$repo/hive_dev.repos" "$src" <<'PY'
import os, sys, yaml
repos = yaml.safe_load(open(sys.argv[1]))['repositories']
todo = {k: v for k, v in repos.items() if not os.path.exists(os.path.join(sys.argv[2], k))}
print(yaml.safe_dump({'repositories': todo}) if todo else '', end='')
PY
)
    if [[ -n "$missing" ]]; then vcs import "$src" <<< "$missing"; else echo "All repositories present."; fi
    ;;
  deps)
    rosdep update --rosdistro "$distro"
    sudo apt-get update
    mapfile -t paths < <(colcon_paths)
    rosdep install --from-paths "${paths[@]}" --ignore-src --rosdistro "$distro" -y
    ;;
  build)
    colcon build --base-paths "$src" --symlink-install --packages-up-to "${@:-${targets[@]}}"
    ;;
  test)
    colcon test --base-paths "$src" --packages-up-to "${targets[@]}" --return-code-on-test-failure
    colcon test-result --verbose
    ;;
  clean)
    rm -rf "$work/build" "$work/install" "$work/log"
    ;;
  bootstrap)
    bash "$repo/scripts/setup.sh" import
    bash "$repo/scripts/setup.sh" deps
    bash "$repo/scripts/setup.sh" build
    ;;
  run)
    source "$work/install/setup.bash"
    exec "$@"
    ;;
  *)
    echo "Usage: $0 {bootstrap|import|deps|build [package...]|test|clean|run <command...>}" >&2
    exit 2
    ;;
esac
