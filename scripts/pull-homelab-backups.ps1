# Copia fuera del equipo de los respaldos del homelab: baja a este PC, por scp, los respaldos de
# ~/backups/buses/ que aún no tenga, comprueba sus sumas SHA-256 y borra los locales más viejos que $KeepDays.
# Lo corre una tarea programada de Windows ("Respaldos buses homelab"); ver docs/guias/DESPLIEGUE-HOMELAB.md.
#
#   powershell -NoProfile -File scripts/pull-homelab-backups.ps1
#   powershell -NoProfile -File scripts/pull-homelab-backups.ps1 -Dest D:\Respaldos\buses
param (
    [string]$HostAlias = "homelab",
    [string]$Remote = "backups/buses",
    [string]$Dest = (Join-Path $env:USERPROFILE "Respaldos\buses-homelab"),
    # 14 días, como el servidor y como promete la página pública de privacidad (models/privacy_text.py).
    [int]$KeepDays = 14
)

$ErrorActionPreference = "Stop"
New-Item -ItemType Directory -Force $Dest | Out-Null
$log = Join-Path $Dest "pull.log"
function Write-Log([string]$msg) {
    $line = "{0} {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $msg
    Add-Content -Path $log -Value $line -Encoding utf8
    Write-Host $line
}

try {
    # Solo carpetas terminadas: backup.sh escribe en <fecha>.partial y la renombra al final.
    $remoteDirs = & ssh -o BatchMode=yes -o ConnectTimeout=20 $HostAlias "cd $Remote && ls -1d 20*Z 20*Z-* 2>/dev/null | grep -v '\.partial$'"
    if ($LASTEXITCODE -ne 0 -and -not $remoteDirs) { throw "ssh a $HostAlias falló (código $LASTEXITCODE)" }

    $nuevos = 0
    foreach ($name in $remoteDirs) {
        $name = $name.Trim()
        if (-not $name) { continue }
        $target = Join-Path $Dest $name
        if (Test-Path (Join-Path $target "SHA256SUMS")) { continue }

        $tmp = "$target.partial"
        if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
        & scp -q -r -o BatchMode=yes "${HostAlias}:$Remote/$name" $tmp
        if ($LASTEXITCODE -ne 0) { throw "scp de $name falló (código $LASTEXITCODE)" }

        # Formato de sha256sum: "<hash>  <archivo>"
        foreach ($line in Get-Content (Join-Path $tmp "SHA256SUMS")) {
            $hash, $file = $line -split '\s+', 2
            $file = $file.TrimStart('*')
            $actual = (Get-FileHash -Algorithm SHA256 (Join-Path $tmp $file)).Hash.ToLower()
            if ($actual -ne $hash.ToLower()) { throw "la suma de $name/$file no coincide" }
        }
        Rename-Item $tmp $name
        $nuevos++
        Write-Log "copiado $name"
    }

    Get-ChildItem $Dest -Directory | Where-Object {
        $_.Name -match '^20\d{6}T\d{6}Z' -and $_.LastWriteTime -lt (Get-Date).AddDays(-$KeepDays)
    } | ForEach-Object {
        Remove-Item -Recurse -Force $_.FullName
        Write-Log "borrado por antigüedad $($_.Name)"
    }

    # Avisar si el último respaldo del servidor tiene más de 2 días: el cron del homelab dejó de respaldar.
    $ultimo = $remoteDirs | Where-Object { $_ -match '^(\d{8})T\d{6}Z$' } | Sort-Object | Select-Object -Last 1
    if ($ultimo) {
        $fecha = [datetime]::ParseExact($ultimo.Substring(0, 8), "yyyyMMdd", $null)
        if ($fecha -lt (Get-Date).Date.AddDays(-2)) { Write-Log "AVISO: el último respaldo diario del homelab es $ultimo" }
    }
    Write-Log "listo: $nuevos nuevos; $(@($remoteDirs).Count) en el servidor"
    Remove-Item -Force (Join-Path $Dest "FAILED") -ErrorAction SilentlyContinue
}
catch {
    Write-Log "FALLÓ: $($_.Exception.Message)"
    Set-Content -Path (Join-Path $Dest "FAILED") -Value $_.Exception.Message -Encoding utf8
    exit 1
}
