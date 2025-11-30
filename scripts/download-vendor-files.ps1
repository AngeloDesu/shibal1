# PowerShell helper: download real vendor bundles to static/vendor
# Run from repository root (HotelDulcee) like: .\scripts\download-vendor-files.ps1

$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path | Split-Path -Parent
$vendorRoot = Join-Path $repoRoot 'static\vendor'

Write-Output "repoRoot: $repoRoot"
Write-Output "vendorRoot: $vendorRoot"

# ensure directories exist
New-Item -ItemType Directory -Path (Join-Path $vendorRoot 'jspdf') -Force | Out-Null
New-Item -ItemType Directory -Path (Join-Path $vendorRoot 'html2pdf') -Force | Out-Null

$jspdfUrl = 'https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js'
$html2pdfUrl = 'https://cdnjs.cloudflare.com/ajax/libs/html2pdf.js/0.9.3/html2pdf.bundle.min.js'

$jspdfOut = Join-Path $vendorRoot 'jspdf\jspdf.umd.min.js'
$html2pdfOut = Join-Path $vendorRoot 'html2pdf\html2pdf.bundle.min.js'

Write-Output "Downloading jsPDF from $jspdfUrl -> $jspdfOut"
Invoke-WebRequest -Uri $jspdfUrl -OutFile $jspdfOut -UseBasicParsing -ErrorAction Stop

Write-Output "Downloading html2pdf from $html2pdfUrl -> $html2pdfOut"
Invoke-WebRequest -Uri $html2pdfUrl -OutFile $html2pdfOut -UseBasicParsing -ErrorAction Stop

Write-Output "Downloads complete. Please commit the files (static/vendor/*) to keep offline support." 
