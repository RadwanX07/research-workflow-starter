#!/usr/bin/env bash
# One-command setup of a modern research toolkit for statistics / data science.
#
#   bash setup/setup.sh             install everything
#   DRY_RUN=1 bash setup/setup.sh   show what would be installed, change nothing
#   bash setup/setup.sh --no-r      skip the R packages (they take the longest)
#
# Installs:
#   R + R packages (tidyverse, renv, targets, quarto, ...)    analysis
#   Quarto                                                    reports and papers from code
#   LaTeX (TeX Live + latexmk + biber)                        journal templates
#   Typst                                                     fast modern typesetting
#   Zotero + Better BibTeX plugin file                         references
#   Git + GitHub CLI, Python + uv                             version control, Python
#   VS Code extensions for LaTeX, Typst, Quarto and R         editing
#
# Supported: CachyOS / Arch / EndeavourOS / Manjaro (tested), Fedora 41+, Debian 13 / Ubuntu 24.04+.
set -uo pipefail

DIR="$(cd "$(dirname "$0")" && pwd)"
DRY="${DRY_RUN:-0}"
SKIP_R=0; [ "${1:-}" = "--no-r" ] && SKIP_R=1
MISSING=()
. /etc/os-release

say()  { printf '\n\033[1;36m== %s ==\033[0m\n' "$*"; }
warn() { printf '\033[1;33m!! %s\033[0m\n' "$*"; }
ok()   { printf '\033[1;32m✓\033[0m %s\n' "$*"; }
run()  { if [ "$DRY" = 1 ]; then echo "  [dry-run] $*"; else "$@"; fi; }
have() { command -v "$1" &>/dev/null; }

apt_has()    { apt-cache policy "$1" 2>/dev/null | grep -q 'Candidate: [^(]'; }
dnf_has()    { dnf -q info "$1" &>/dev/null; }
pacman_has() { pacman -Si "$1" &>/dev/null; }

install_available() {   # $1 = check fn, $2 = install cmd, rest = packages
  local check="$1" inst="$2"; shift 2
  local ok=()
  for p in "$@"; do if $check "$p"; then ok+=("$p"); else MISSING+=("$p"); fi; done
  echo "  installing: ${ok[*]:-nothing}"
  [ ${#ok[@]} -gt 0 ] && run sudo $inst "${ok[@]}"
}

# Latest release asset URL from GitHub matching a regex.
# $1 = owner/repo, $2 = regex for the asset, $3 = asset name template with {v} for the
# version (used when the API is rate-limited: shared/university networks hit this often).
gh_asset() {
  local url=""
  if have gh && gh auth status &>/dev/null; then
    url=$(gh api "repos/$1/releases/latest" --jq '.assets[].browser_download_url' 2>/dev/null | grep -E "$2" | head -1)
  fi
  [ -z "$url" ] && url=$(curl -fsSL "https://api.github.com/repos/$1/releases/latest" 2>/dev/null \
    | grep -oE '"browser_download_url": *"[^"]+"' | cut -d'"' -f4 | grep -E "$2" | head -1)
  if [ -z "$url" ] && [ -n "${3:-}" ]; then
    local tag; tag=$(curl -fsSI "https://github.com/$1/releases/latest" | grep -i '^location:' | sed -E 's#.*/tag/([^[:space:]]+).*#\1#')
    [ -n "$tag" ] && url="https://github.com/$1/releases/download/$tag/${3//\{v\}/${tag#v}}"
  fi
  echo "$url"
}

ARCH_DEB=$(dpkg --print-architecture 2>/dev/null || echo amd64)

# ======================================================================
say "1/6  System packages ($PRETTY_NAME)"
if have pacman; then
  install_available pacman_has "pacman -S --needed --noconfirm" \
    r gcc-fortran \
    texlive-basic texlive-latex texlive-latexextra texlive-fontsrecommended \
    texlive-mathscience texlive-binextra texlive-bibtexextra biber \
    typst zotero git github-cli python uv \
    curl libxml2 openssl harfbuzz fribidi freetype2 libpng libtiff libjpeg-turbo fontconfig
  # Quarto: official binary from the AUR, else the copy bundled with RStudio
  if ! have quarto; then
    if have paru || have yay; then
      helper=$(command -v paru || command -v yay)
      run "$helper" -S --needed --noconfirm quarto-cli-bin || MISSING+=(quarto)
    fi
  fi

elif have dnf; then
  install_available dnf_has "dnf install -y" \
    R-core R-core-devel gcc-gfortran \
    texlive-scheme-medium latexmk biber \
    typst git gh python3 uv \
    libcurl-devel openssl-devel libxml2-devel harfbuzz-devel fribidi-devel \
    freetype-devel libpng-devel libtiff-devel libjpeg-turbo-devel fontconfig-devel
  if ! have quarto; then
    url=$(gh_asset quarto-dev/quarto-cli 'linux-x86_64\.rpm$' 'quarto-{v}-linux-x86_64.rpm')
    if [[ "$url" == *.rpm ]]; then run sudo dnf install -y "$url"; else MISSING+=(quarto); fi
  fi
  MISSING+=("zotero (Flatpak: flatpak install flathub org.zotero.Zotero)")

elif have apt-get; then
  run sudo apt-get update
  install_available apt_has "apt-get install -y" \
    r-base r-base-dev gfortran \
    texlive-latex-extra texlive-fonts-recommended texlive-science latexmk biber \
    git gh python3 curl \
    libcurl4-openssl-dev libssl-dev libxml2-dev libharfbuzz-dev libfribidi-dev \
    libfreetype-dev libpng-dev libtiff-dev libjpeg-dev libfontconfig1-dev
  if ! have quarto; then
    url=$(gh_asset quarto-dev/quarto-cli "linux-${ARCH_DEB}\.deb$" "quarto-{v}-linux-${ARCH_DEB}.deb")
    if [ -n "$url" ]; then
      tmp=$(mktemp -d); run curl -fsSL -o "$tmp/quarto.deb" "$url"; run sudo apt-get install -y "$tmp/quarto.deb"; rm -rf "$tmp"
    else MISSING+=(quarto); fi
  fi
  MISSING+=("typst (download: https://github.com/typst/typst/releases)" "uv (https://docs.astral.sh/uv/)" "zotero (Flatpak: flatpak install flathub org.zotero.Zotero)")
else
  warn "Unsupported distro. Install R, Quarto, TeX Live, Typst and Zotero by hand."
fi

# Last resort for Quarto: the copy that ships inside RStudio
if ! have quarto && [ -x /usr/lib/rstudio/resources/app/bin/quarto/bin/quarto ]; then
  run mkdir -p "$HOME/.local/bin"
  run ln -sf /usr/lib/rstudio/resources/app/bin/quarto/bin/quarto "$HOME/.local/bin/quarto"
  ok "Using the Quarto bundled with RStudio (~/.local/bin/quarto)"
  MISSING=("${MISSING[@]/quarto}")
fi

# ======================================================================
say "2/6  R packages"
if [ $SKIP_R = 1 ]; then echo "  skipped (--no-r)"
elif have Rscript; then
  if [ "$DRY" = 1 ]; then echo "  [dry-run] Rscript $DIR/r-packages.R"
  else Rscript "$DIR/r-packages.R" || warn "Some R packages failed; see the message above."; fi
else warn "R is not installed, skipping R packages."; fi

# ======================================================================
say "3/6  VS Code extensions"
if have code; then
  while read -r ext; do
    [[ -z "$ext" || "$ext" == \#* ]] && continue
    run code --install-extension "$ext" --force >/dev/null && ok "$ext"
  done < "$DIR/vscode-extensions.txt"
else echo "  VS Code not found, skipping (extensions listed in setup/vscode-extensions.txt)"; fi

# ======================================================================
say "4/6  Zotero Better BibTeX"
BBT_DIR="$HOME/Downloads"
url=$(gh_asset retorquere/zotero-better-bibtex '\.xpi$' 'zotero-better-bibtex-{v}.xpi')
if [ -n "$url" ]; then
  run mkdir -p "$BBT_DIR"
  run curl -fsSL -o "$BBT_DIR/zotero-better-bibtex.xpi" "$url"
  ok "Downloaded to $BBT_DIR/zotero-better-bibtex.xpi"
  echo "  Install it: Zotero → Tools → Plugins → drag the .xpi file into the window → restart Zotero."
else warn "Could not reach GitHub; download Better BibTeX from github.com/retorquere/zotero-better-bibtex/releases"; fi

# ======================================================================
say "5/6  Git identity"
if [ -z "$(git config --global user.name 2>/dev/null)" ]; then
  echo "  Git has no name/email yet. Set them once (use GitHub's private noreply email if you like):"
  echo "    git config --global user.name  \"Your Name\""
  echo "    git config --global user.email \"you@example.com\""
else ok "git user: $(git config --global user.name)"; fi

# ======================================================================
say "6/6  Research folder"
run mkdir -p "$HOME/Documents/Research"
ok "~/Documents/Research"

say "Done"
for t in R quarto pdflatex latexmk biber typst zotero git gh uv; do
  if have "$t"; then ok "$t"; else warn "$t not found"; fi
done
if [ ${#MISSING[@]} -gt 0 ]; then
  echo; warn "Install these by hand (not in this distro's repos):"
  for m in "${MISSING[@]}"; do [ -n "$m" ] && echo "   - $m"; done
fi
echo
echo "Next: create your first project with   bash scripts/new-project.sh my-study"
