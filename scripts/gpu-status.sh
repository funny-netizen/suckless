#!/bin/sh
# GPU/VRAM status untuk slstatus (NVIDIA).
# Tanpa argumen / "all": satu query nvidia-smi untuk GPU+VRAM sekaligus,
# output sudah termasuk kode warna dwm dan marker klik section 5/6.
# Arg "gpu" | "vram": output teks polos (kompatibilitas).
case "${1:-all}" in
  gpu)
    val=$(nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null | head -1)
    [ -n "$val" ] && printf 'GPU %s%%' "$val"
    ;;
  vram)
    val=$(nvidia-smi --query-gpu=memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null \
          | head -1 | awk -F', *' '{printf "%d", $1 * 100 / $2}')
    [ -n "$val" ] && printf 'VRAM %s%%' "$val"
    ;;
  all)
    data=$(nvidia-smi --query-gpu=utilization.gpu,memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null \
          | head -1)
    [ -n "$data" ] || exit 0
    util=${data%%,*}
    rest=${data#*,}
    used=${rest%%,*}
    total=${rest#*,}
    util=${util# }; used=${used# }; total=${total# }
    case "$used:$total" in
      *[!0-9:]*) exit 0 ;;
    esac
    [ "$total" -gt 0 ] || exit 0
    vram=$((used * 100 / total))
    printf '^c#9db891^\005GPU %s%%\005 ^c#8fb8b6^\006VRAM %s%%\006 ^c#565f89^│ ' "$util" "$vram"
    ;;
esac
