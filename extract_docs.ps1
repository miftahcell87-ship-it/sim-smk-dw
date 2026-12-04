$word = New-Object -ComObject Word.Application
$word.Visible = $false

$files = @(
    "1-6.docx",
    "7-8.GURU BK.docx",
    "9.WALI KELAS.docx",
    "10-11.BENDAHARA SEKOLAH.docx",
    "12.KEP.TATA USAHA.docx",
    "13.KEP.LAB KOMPUTER.docx",
    "14.KEP BENGKEL.docx",
    "15.KEPALA PERPUSTAKAAN.docx",
    "16.KEP LAB IPAS.docx"
)

$basePath = "f:\PROJEK APLIKASI\APLIKASI SEKOLAH SMK SAS"

foreach ($file in $files) {
    $fullPath = Join-Path $basePath $file
    $outName = [System.IO.Path]::GetFileNameWithoutExtension($file) + ".txt"
    $outPath = Join-Path $basePath "extracted\$outName"
    
    if (-not (Test-Path (Join-Path $basePath "extracted"))) {
        New-Item -ItemType Directory -Path (Join-Path $basePath "extracted") | Out-Null
    }
    
    try {
        $doc = $word.Documents.Open($fullPath)
        $text = $doc.Content.Text
        $doc.Close($false)
        $text | Out-File -FilePath $outPath -Encoding UTF8
        Write-Host "Extracted: $file -> $outName"
    } catch {
        Write-Host "Error extracting $file : $_"
    }
}

$word.Quit()
[System.Runtime.Interopservices.Marshal]::ReleaseComObject($word) | Out-Null
Write-Host "Done!"
