# Vuruş sandbox'ı için küçük statik sunucu.
# Bu betiğin bulunduğu klasörü (PSScriptRoot) http://localhost:8765/ adresinde sunar.
# Kullanım: powershell -NoProfile -ExecutionPolicy Bypass -File serve.ps1
param([int]$Port = 8765)

$ErrorActionPreference = 'Stop'
$ayrac = [System.IO.Path]::DirectorySeparatorChar
$kok = [System.IO.Path]::GetFullPath($PSScriptRoot)
if (-not $kok.EndsWith([string]$ayrac)) { $kok += $ayrac }

# Uzantı -> MIME tipi
$mime = @{
    '.html' = 'text/html; charset=utf-8'
    '.htm'  = 'text/html; charset=utf-8'
    '.js'   = 'text/javascript; charset=utf-8'
    '.mjs'  = 'text/javascript; charset=utf-8'
    '.css'  = 'text/css; charset=utf-8'
    '.json' = 'application/json; charset=utf-8'
    '.md'   = 'text/markdown; charset=utf-8'
    '.txt'  = 'text/plain; charset=utf-8'
    '.png'  = 'image/png'
    '.jpg'  = 'image/jpeg'
    '.jpeg' = 'image/jpeg'
    '.gif'  = 'image/gif'
    '.svg'  = 'image/svg+xml'
    '.ico'  = 'image/x-icon'
    '.webp' = 'image/webp'
    '.wasm' = 'application/wasm'
    '.glb'  = 'model/gltf-binary'
    '.gltf' = 'model/gltf+json'
}

function Send-Yanit($yanit, [int]$kod, [string]$metin) {
    $yanit.StatusCode = $kod
    $yanit.ContentType = 'text/plain; charset=utf-8'
    $bayt = [System.Text.Encoding]::UTF8.GetBytes($metin)
    $yanit.ContentLength64 = $bayt.Length
    $yanit.OutputStream.Write($bayt, 0, $bayt.Length)
}

$dinleyici = New-Object System.Net.HttpListener
$dinleyici.Prefixes.Add("http://localhost:$Port/")
$dinleyici.Start()
Write-Host "Sunucu calisiyor: http://localhost:$Port/  (kok: $kok)  Durdurmak icin Ctrl+C"

try {
    while ($dinleyici.IsListening) {
        # Ctrl+C'nin işleyebilmesi için zaman aşımlı bekleme
        $asenkron = $dinleyici.BeginGetContext($null, $null)
        while (-not $asenkron.AsyncWaitHandle.WaitOne(500)) { }
        $baglam = $dinleyici.EndGetContext($asenkron)
        $istek = $baglam.Request
        $yanit = $baglam.Response
        try {
            $yanit.Headers.Add('Cache-Control', 'no-store')
            $yol = [System.Uri]::UnescapeDataString($istek.Url.AbsolutePath)
            if ($yol.EndsWith('/')) { $yol += 'index.html' }
            $goreli = $yol.TrimStart('/').Replace('/', [string]$ayrac)
            $tam = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($kok, $goreli))
            # Yol kaçışı koruması: çözümlenen yol kök klasörün içinde olmalı
            if (-not $tam.StartsWith($kok, [System.StringComparison]::OrdinalIgnoreCase)) {
                Send-Yanit $yanit 403 'Yasak'
            }
            elseif (-not [System.IO.File]::Exists($tam)) {
                Send-Yanit $yanit 404 'Bulunamadi'
            }
            else {
                $uzanti = [System.IO.Path]::GetExtension($tam).ToLowerInvariant()
                $tip = $mime[$uzanti]
                if (-not $tip) { $tip = 'application/octet-stream' }
                $bayt = [System.IO.File]::ReadAllBytes($tam)
                $yanit.StatusCode = 200
                $yanit.ContentType = $tip
                $yanit.ContentLength64 = $bayt.Length
                if ($istek.HttpMethod -ne 'HEAD') { $yanit.OutputStream.Write($bayt, 0, $bayt.Length) }
            }
            Write-Host ("{0} {1} -> {2}" -f $istek.HttpMethod, $istek.Url.AbsolutePath, $yanit.StatusCode)
        }
        catch {
            try { Send-Yanit $yanit 500 'Sunucu hatasi' } catch { }
        }
        finally {
            try { $yanit.OutputStream.Close() } catch { }
        }
    }
}
finally {
    $dinleyici.Stop()
    $dinleyici.Close()
}
