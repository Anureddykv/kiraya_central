$path = 'C:\Users\avenkat3\Downloads\KCAPPtestreport_v2_with_expected_results.docx'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::OpenRead($path)
$entry = $zip.GetEntry('word/document.xml')
$reader = New-Object System.IO.StreamReader($entry.Open())
$xml = $reader.ReadToEnd()
$reader.Close()
$zip.Dispose()
$xml -replace '</w:p>', "`n" -replace '<[^>]+>', ''
