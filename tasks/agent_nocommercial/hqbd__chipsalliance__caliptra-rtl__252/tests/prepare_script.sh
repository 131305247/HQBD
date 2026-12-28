#!/bin/bash
set -euo pipefail

cd /home/caliptra-rtl
git checkout -q f34255ee071319b884fba171c52d19107601489e
git submodule update --init --recursive || true

mkdir -p /home/caliptra-rtl/.hqbd-bin
cat > /home/caliptra-rtl/.hqbd-bin/git <<'EOF'
#!/bin/bash
if [[ "$1" == "apply" && "$2" == "/home/fix.patch" ]]; then
  exec /usr/bin/git apply --whitespace=nowarn --exclude=docs/Caliptra_Integration_Specification.pdf "$2"
fi
exec /usr/bin/git "$@"
EOF
chmod +x /home/caliptra-rtl/.hqbd-bin/git

if ! grep -q '/home/caliptra-rtl/.hqbd-bin' /etc/caliptra_bash_env; then
  printf 'export PATH=/home/caliptra-rtl/.hqbd-bin:$PATH\n' >> /etc/caliptra_bash_env
fi
