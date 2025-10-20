# PowerShell script to clean SVG by replacing foreignObject with standard SVG text elements
param(
    [string]$InputFile = "C:\Users\Asus\Downloads\Untitled diagram-2025-10-08-132232.svg",
    [string]$OutputFile = "C:\Users\Asus\IdeaProjects\Rapport_ENSIAS___Template_PFA\images\diagrammes\premiere-connexion-cleaned-fixed.svg"
)

Write-Host "Cleaning SVG file: $InputFile"
Write-Host "Output file: $OutputFile"

# Read the SVG content
$svgContent = Get-Content -Path $InputFile -Raw -Encoding UTF8

# Function to extract text from foreignObject
function Extract-TextFromForeignObject {
    param([string]$foreignObjectXml)
    
    # Extract text content from the foreignObject
    if ($foreignObjectXml -match '<div[^>]*>(.*?)</div>') {
        $divContent = $matches[1]
        # Remove HTML tags and get clean text
        $cleanText = $divContent -replace '<[^>]+>', '' -replace '&lt;', '<' -replace '&gt;', '>' -replace '&amp;', '&'
        return $cleanText.Trim()
    }
    return ""
}

# Simple approach: Replace foreignObject with basic text elements
# First, let's handle the main node labels
$nodePattern = '<foreignObject[^>]*width="([^"]*)"[^>]*height="([^"]*)"[^>]*>(.*?)</foreignObject>'

$cleanedContent = $svgContent -replace $nodePattern, {
    param($match)
    
    $width = $matches[1]
    $height = $matches[2]
    $foreignObjectContent = $matches[3]
    
    # Extract text from foreignObject
    $text = Extract-TextFromForeignObject $foreignObjectContent
    
    if ($text -ne "") {
        # Create a simple text element (we'll position it manually)
        return "<text text-anchor='middle' font-family='Arial, sans-serif' font-size='12' fill='black'>$text</text>"
    }
    
    return ""
}

# Write the cleaned content to output file
$cleanedContent | Set-Content -Path $OutputFile -Encoding UTF8

Write-Host "SVG cleaning completed!"
Write-Host "Cleaned file saved to: $OutputFile"
