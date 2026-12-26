#!/usr/bin/env bash
# Hive Robot workspace helper, used by the dev container and the VS Code tasks.
#
# Sources are the sibling checkouts of this repository. build, install and log go to
# $BUILD_ROOT (the dev container sets ~/hive_ws, persisted on the host). colcon builds only
# the targets below and their dependencies, so other checkouts next to this one are ignored.
set -eo pipefail
distro=${ROS_DISTRO:-lyrical}
# shellcheck source=/dev/null
source "/opt/ros/$distro/setup.bash"
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
src=$(dirname "$repo")
work=${BUILD_ROOT:-$HOME/hive_ws}

# Top-level packages of the development workspace: robot, simulation and visualization.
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
    colcon build --base-paths "$src" --symlink-install --packages-up-to "${@:-${targets[@]}}" \
      --cmake-args -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
    # One compile_commands.json for IntelliSense and clang-tidy.
    python3 - "$work/build" <<'PY'
import glob, json, os, sys
entries = [e for f in sorted(glob.glob(os.path.join(sys.argv[1], '*', 'compile_commands.json')))
           for e in json.load(open(f))]
json.dump(entries, open(os.path.join(sys.argv[1], 'compile_commands.json'), 'w'), indent=1)
PY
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
  clang-format)
    # Checks only packages that ship a .clang-format.
    mapfile -t files < <(colcon_paths | xargs -I{} find {} -regex '.*\.\(c\|cc\|cpp\|h\|hpp\)$')
    [[ ${#files[@]} -eq 0 ]] || clang-format --dry-run --Werror --style=file --fallback-style=none "${files[@]}"
    ;;
  cppcheck)
    mapfile -t dirs < <(colcon_paths | xargs -I{} find {} -maxdepth 1 -type d -name src)
    [[ ${#dirs[@]} -eq 0 ]] || cppcheck --enable=warning,style,performance,portability --inline-suppr \
      --std=c++20 --quiet "${dirs[@]}"
    ;;
  shellcheck)
    shellcheck "$repo"/scripts/*.sh
    ;;
  run)
    # shellcheck source=/dev/null
    source "$work/install/setup.bash"
    exec "$@"
    ;;
  *)
    echo "Usage: $0 {bootstrap|import|deps|build [package...]|test|clean|clang-format|cppcheck|shellcheck|run <command...>}" >&2
    exit 2
    ;;
esac
