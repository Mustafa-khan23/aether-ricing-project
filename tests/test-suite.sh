#!/usr/bin/env bash
# =============================================================================
# Aether Ricing Project — Automated Verification & Test Suite
# Copyright (c) 2026 Mustafa Khan
# =============================================================================
# Validates script syntax, configuration schemas, and end-to-end workflows
# (backup, restore, terminal, shell, reset, uninstall, installer dry-run)
# inside an isolated temporary HOME directory.
#
# Usage:
#   bash tests/test-suite.sh
# =============================================================================

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

PASS=0
FAIL=0

pass() { echo "[PASS] $*"; PASS=$((PASS + 1)); }
fail() { echo "[FAIL] $*" >&2; FAIL=$((FAIL + 1)); }

run_test() {
    local name="$1"
    shift
    if "$@" >/dev/null 2>&1; then
        pass "$name"
    else
        fail "$name"
    fi
}

echo "=========================================="
echo " Aether Ricing Project — Test Suite"
echo "=========================================="

# 1. Shell syntax checks
while IFS= read -r -d '' script; do
    rel="${script#"${PROJECT_DIR}/"}"
    run_test "bash -n ${rel}" bash -n "$script"
done < <(find "$PROJECT_DIR" -maxdepth 4 -name "*.sh" -not -path "*/.git/*" -not -path "*/.agent*" -not -path "*/.opencode*" -print0 | sort -z)

if command -v zsh &>/dev/null; then
    for zf in shell/zsh/aether.zsh shell/zsh/plugins.zsh shell/zsh/zshrc.template; do
        run_test "zsh -n ${zf}" zsh -n "${PROJECT_DIR}/${zf}"
    done
fi

# 2. Config file validation (JSONC, TOML, INI, QML braces)
if command -v python3 &>/dev/null; then
    run_test "Validate fastfetch JSONC" python3 -c "
import json, pathlib
text = pathlib.Path('${PROJECT_DIR}/shell/fastfetch/config.jsonc').read_text()
json.loads(text)
"
    run_test "Validate Alacritty TOML" python3 -c "
import tomllib, pathlib
for p in ['terminal/alacritty/aether.toml', 'terminal/alacritty/alacritty.toml']:
    tomllib.loads(pathlib.Path('${PROJECT_DIR}/' + p).read_text())
"
    run_test "Validate QML balanced braces (Main.qml)" python3 -c "
import pathlib
t = pathlib.Path('${PROJECT_DIR}/sddm/theme/aether/Main.qml').read_text()
assert t.count('{') == t.count('}'), 'Unbalanced braces in Main.qml'
assert 'import SddmComponents 2.0' in t
"
fi

# 3. Sandboxed HOME workflow tests
TMP_ROOT="$(mktemp -d)"
trap 'rm -rf "$TMP_ROOT"' EXIT

SANDBOX_HOME="${TMP_ROOT}/home"
MOCK_BIN="${TMP_ROOT}/bin"
mkdir -p "$SANDBOX_HOME/.config/gtk-3.0" "$SANDBOX_HOME/.config/gtk-4.0" "$MOCK_BIN"

# Seed user files before backup/install
echo "# User custom zshrc line" > "$SANDBOX_HOME/.zshrc"
echo "[Settings]" > "$SANDBOX_HOME/.config/gtk-3.0/settings.ini"

# Test backup.sh
run_test "backup.sh creates timestamped backup & latest symlink" \
    env HOME="$SANDBOX_HOME" bash "${PROJECT_DIR}/backup.sh"

if [[ -L "$SANDBOX_HOME/aether-backups/latest" && -f "$SANDBOX_HOME/aether-backups/latest/manifest.txt" ]]; then
    pass "backup.sh manifest.txt and latest symlink verified"
else
    fail "backup.sh manifest.txt or latest symlink missing"
fi

# Test terminal/setup.sh
run_test "terminal/setup.sh --all --opacity glass --non-interactive" \
    env HOME="$SANDBOX_HOME" bash "${PROJECT_DIR}/terminal/setup.sh" --all --opacity glass --non-interactive

if grep -q "background_opacity 0.85" "$SANDBOX_HOME/.config/kitty/kitty.conf" && \
   grep -q "opacity = 0.85" "$SANDBOX_HOME/.config/alacritty/alacritty.toml"; then
    pass "terminal/setup.sh glass opacity applied to Kitty & Alacritty"
else
    fail "terminal/setup.sh glass opacity not applied"
fi

# Test invalid opacity rejection
if ! env HOME="$SANDBOX_HOME" bash "${PROJECT_DIR}/terminal/setup.sh" --opacity invalid >/dev/null 2>&1; then
    pass "terminal/setup.sh rejects invalid opacity mode"
else
    fail "terminal/setup.sh accepted invalid opacity mode"
fi

# Test shell/setup.sh idempotency & non-destructive injection
run_test "shell/setup.sh --non-interactive (first run)" \
    env HOME="$SANDBOX_HOME" bash "${PROJECT_DIR}/shell/setup.sh" --non-interactive
run_test "shell/setup.sh --non-interactive (idempotent second run)" \
    env HOME="$SANDBOX_HOME" bash "${PROJECT_DIR}/shell/setup.sh" --non-interactive

if grep -q "# User custom zshrc line" "$SANDBOX_HOME/.zshrc" && \
   [[ "$(grep -c "# >>> Aether Shell Additions >>>" "$SANDBOX_HOME/.zshrc")" -eq 1 ]]; then
    pass "shell/setup.sh preserves user .zshrc and injects single bounded block"
else
    fail "shell/setup.sh .zshrc injection failed"
fi

# Test reset-component.sh
run_test "reset-component.sh --help" bash "${PROJECT_DIR}/scripts/utilities/reset-component.sh" --help
run_test "reset-component.sh kitty" env HOME="$SANDBOX_HOME" bash "${PROJECT_DIR}/scripts/utilities/reset-component.sh" kitty
if [[ ! -f "$SANDBOX_HOME/.config/kitty/aether-theme.conf" ]]; then
    pass "reset-component.sh kitty removed Kitty theme"
else
    fail "reset-component.sh kitty left theme behind"
fi

# Test health-check.sh
run_test "health-check.sh runs cleanly" env HOME="$SANDBOX_HOME" bash "${PROJECT_DIR}/scripts/utilities/health-check.sh"

# Test uninstall.sh
run_test "uninstall.sh --non-interactive" \
    env HOME="$SANDBOX_HOME" bash "${PROJECT_DIR}/uninstall.sh" --non-interactive

if grep -q "# User custom zshrc line" "$SANDBOX_HOME/.zshrc" && \
   ! grep -q "# >>> Aether Shell Additions >>>" "$SANDBOX_HOME/.zshrc"; then
    pass "uninstall.sh removed Aether block while preserving user .zshrc"
else
    fail "uninstall.sh failed to clean .zshrc safely"
fi

# Test restore.sh
run_test "restore.sh --latest --scope all --non-interactive" \
    env HOME="$SANDBOX_HOME" bash "${PROJECT_DIR}/restore.sh" --latest --scope all --non-interactive

# Test install.sh --dry-run with mocked Arch/Plasma tools
cat > "$MOCK_BIN/plasmashell" <<'EOF'
#!/usr/bin/env bash
echo "plasmashell 6.2.0"
EOF
cat > "$MOCK_BIN/kwriteconfig6" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF
cat > "$MOCK_BIN/qdbus6" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF
cat > "$MOCK_BIN/pacman" <<'EOF'
#!/usr/bin/env bash
exit 0
EOF
chmod +x "$MOCK_BIN"/*

if [[ -f /etc/arch-release ]]; then
    run_test "install.sh --dry-run --non-interactive" \
        env HOME="$SANDBOX_HOME" PATH="${MOCK_BIN}:${PATH}" bash "${PROJECT_DIR}/install.sh" --dry-run --non-interactive
else
    # On non-Arch hosts, verify --help and --list-profiles work cleanly
    run_test "install.sh --help" bash "${PROJECT_DIR}/install.sh" --help
    run_test "install.sh --list-profiles" bash "${PROJECT_DIR}/install.sh" --list-profiles
fi

echo "=========================================="
echo " Results: ${PASS} passed, ${FAIL} failed"
echo "=========================================="

[[ "$FAIL" -eq 0 ]]
