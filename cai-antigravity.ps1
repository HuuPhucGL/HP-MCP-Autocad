# CAI-ANTIGRAVITY.PS1 - Cai HP MCP AutoCAD cho Antigravity (Google)
# Cong dung : tai/cap nhat repo vao C:\HP-MCP-Autocad, cai thu vien (uv sync),
#             them muc "hp-mcp-autocad" vao ~/.gemini/config/mcp_config.json.
#             Sao luu file cau hinh truoc khi sua, giu nguyen cac MCP khac, khong ghi de muc da co.
# Cach dung : powershell -ExecutionPolicy Bypass -File cai-antigravity.ps1 [-ThuMuc C:\HP-MCP-Autocad] [-ChiKiemTra]
# Ngay viet : 04/12/2026
param(
  [string]$ThuMuc = "C:\HP-MCP-Autocad",
  [switch]$ChiKiemTra
)
$ErrorActionPreference = "Stop"
function Bao($ten, $ok, $ghichu) { "{0,-28} {1,-6} {2}" -f $ten, $(if ($ok) { "DAT" } else { "THIEU" }), $ghichu }

# 1. Kiem tra may
$git = Get-Command git -ErrorAction SilentlyContinue
$uv  = Get-Command uv  -ErrorAction SilentlyContinue
$acad = Get-ChildItem "C:\Program Files\Autodesk\AutoCAD*\acad.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
$cfgDir = Join-Path $env:USERPROFILE ".gemini\config"
$cfg = Join-Path $cfgDir "mcp_config.json"
Bao "Git" $git "can de tai repo (https://git-scm.com)"
Bao "uv" $uv "cai: powershell -c `"irm https://astral.sh/uv/install.ps1 | iex`""
Bao "AutoCAD (ban day du / LT 2024+)" $acad $(if ($acad) { $acad.FullName } else { "khong co thi chi chay che do ezdxf" })
Bao "Antigravity (~/.gemini)" (Test-Path (Join-Path $env:USERPROFILE ".gemini")) "mo Antigravity va dang nhap it nhat 1 lan"
if ($ChiKiemTra) { exit 0 }
if (-not $git -or -not $uv) { Write-Host "Thieu Git hoac uv -> cai roi chay lai."; exit 2 }

# 2. Tai / cap nhat ma
if (Test-Path (Join-Path $ThuMuc ".git")) { git -C $ThuMuc pull -q }
elseif (Test-Path $ThuMuc) { Write-Host "Thu muc $ThuMuc da co nhung khong phai repo -> chon -ThuMuc khac."; exit 3 }
else { git clone -q https://github.com/HuuPhucGL/HP-MCP-Autocad.git $ThuMuc }

# 3. Cai thu vien
Push-Location $ThuMuc; uv sync -q; Pop-Location
$py = Join-Path $ThuMuc ".venv\Scripts\python.exe"
if (-not (Test-Path $py)) { throw "uv sync khong tao duoc $py" }

# 4. Them vao cau hinh MCP cua Antigravity (sao luu truoc, khong ghi de muc da co)
New-Item -ItemType Directory -Force $cfgDir | Out-Null
if (Test-Path $cfg) {
  Copy-Item $cfg ($cfg + ".bak-" + (Get-Date -Format "yyMMdd-HHmmss"))
  $json = Get-Content $cfg -Raw -Encoding UTF8 | ConvertFrom-Json
} else { $json = [pscustomobject]@{} }
if (-not $json.PSObject.Properties["mcpServers"]) { $json | Add-Member mcpServers ([pscustomobject]@{}) }
if ($json.mcpServers.PSObject.Properties["hp-mcp-autocad"]) {
  Write-Host "Muc hp-mcp-autocad da co trong $cfg -> giu nguyen."
} else {
  $muc = [pscustomobject]@{
    command = $py; args = @("-m", "autocad_mcp"); cwd = $ThuMuc
    env = [pscustomobject]@{ AUTOCAD_MCP_BACKEND = "auto" }; timeoutSeconds = 600
  }
  $json.mcpServers | Add-Member "hp-mcp-autocad" $muc
  # Ghi UTF-8 khong BOM
  [IO.File]::WriteAllText($cfg, ($json | ConvertTo-Json -Depth 10), (New-Object Text.UTF8Encoding $false))
  Write-Host "Da them hp-mcp-autocad vao $cfg"
}

# 5. Thu may chu (che do ezdxf, khong dung AutoCAD)
$env:AUTOCAD_MCP_BACKEND = "ezdxf"
$ok = & $py -c "import asyncio;from autocad_mcp.client import get_backend;print('HP_BACKEND=' + asyncio.run(get_backend()).name)" 2>$null | Select-String "HP_BACKEND=" | Select-Object -Last 1
$ok = "$ok"
Bao "May chu MCP khoi dong" ($ok -match "ezdxf") $ok
Write-Host ""
Write-Host "CON LAI NGUOI DUNG TU LAM:"
Write-Host " 1. Trong AutoCAD: APPLOAD -> chon $ThuMuc\lisp-code\mcp_dispatch.lsp -> Load (them vao Startup Suite)."
Write-Host " 2. Trong Antigravity: mo Manage MCP Servers -> Refresh (hoac khoi dong lai Antigravity)."
Write-Host " 3. Hoi Antigravity: 'Kiem tra ket noi hp-mcp-autocad: system status'. Dung la backend file_ipc."
exit 0
