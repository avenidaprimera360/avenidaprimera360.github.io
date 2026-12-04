# Servidor local sencillo para ver la página y el recorrido 360 en el navegador.
# Solo sirve los archivos de esta carpeta, en http://localhost:8080 (solo tu computador).
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$port = 8080
$types = @{
  ".html"="text/html; charset=utf-8"; ".js"="text/javascript"; ".css"="text/css"; ".json"="application/json";
  ".xml"="text/xml"; ".svg"="image/svg+xml"; ".png"="image/png"; ".jpg"="image/jpeg"; ".jpeg"="image/jpeg";
  ".webp"="image/webp"; ".gif"="image/gif"; ".mp4"="video/mp4"; ".webm"="video/webm"; ".mp3"="audio/mpeg";
  ".ogg"="audio/ogg"; ".wav"="audio/wav"; ".m4a"="audio/mp4"; ".woff"="font/woff"; ".woff2"="font/woff2"; ".ttf"="font/ttf"; ".ico"="image/x-icon"
}
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:$port/")
$l.Start()
Write-Host ""
Write-Host "  Pagina abierta en http://localhost:$port"
Write-Host "  Deja esta ventana abierta mientras la ves. Para apagar, cierrala."
Write-Host ""
Start-Process "http://localhost:$port/index.html"
while ($l.IsListening) {
  try {
    $c = $l.GetContext()
    $path = [Uri]::UnescapeDataString($c.Request.Url.AbsolutePath.TrimStart('/'))
    if ($path -eq "") { $path = "index.html" }
    $file = [IO.Path]::GetFullPath((Join-Path $root $path))
    if ($file.StartsWith($root) -and (Test-Path $file -PathType Leaf)) {
      $ext = [IO.Path]::GetExtension($file).ToLower()
      $c.Response.ContentType = $(if ($types[$ext]) { $types[$ext] } else { "application/octet-stream" })
      $bytes = [IO.File]::ReadAllBytes($file)
      $c.Response.ContentLength64 = $bytes.Length
      $c.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    } else { $c.Response.StatusCode = 404 }
    $c.Response.OutputStream.Close()
  } catch { }
}
