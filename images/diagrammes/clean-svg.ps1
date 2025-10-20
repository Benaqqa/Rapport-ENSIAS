# PowerShell script to clean SVG by replacing foreignObject with standard SVG text elements
param(
    [string]$InputFile = "C:\Users\Asus\Downloads\Untitled diagram-2025-10-08-132232.svg",
    [string]$OutputFile = "C:\Users\Asus\IdeaProjects\Rapport_ENSIAS___Template_PFA\images\diagrammes\premiere-connexion-cleaned.svg"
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

# Function to get position from transform attribute
function Get-PositionFromTransform {
    param([string]$transform)
    
    if ($transform -match 'translate\(([^,]+),\s*([^)]+)\)') {
        return @{
            x = [double]$matches[1]
            y = [double]$matches[2]
        }
    }
    return @{ x = 0; y = 0 }
}

# Replace foreignObject elements with SVG text elements
$pattern = '<g[^>]*transform="translate\([^"]*\)"[^>]*>.*?<foreignObject[^>]*width="([^"]*)"[^>]*height="([^"]*)"[^>]*>(.*?)</foreignObject>.*?</g>'

$cleanedContent = $svgContent -replace $pattern, {
    param($match)
    
    $width = $matches[1]
    $height = $matches[2]
    $foreignObjectContent = $matches[3]
    
    # Extract text from foreignObject
    $text = Extract-TextFromForeignObject $foreignObjectContent
    
    # Get the transform from the parent g element
    if ($match -match 'transform="translate\(([^,]+),\s*([^)]+)\)"') {
        $x = [double]$matches[1]
        $y = [double]$matches[2]
        
        # Calculate text position (center the text in the foreignObject)
        $textX = $x
        $textY = $y + ([double]$height / 2) + 5  # Offset for text baseline
        
        # Create SVG text element
        return "<text x=`"$textX`" y=`"$textY`" text-anchor=`"middle`" font-family=`"Arial, sans-serif`" font-size=`"12`" fill=`"black`">$text</text>"
    }
    
    return $match
}

# Also handle standalone foreignObject elements in edge labels
$edgeLabelPattern = '<foreignObject[^>]*width="([^"]*)"[^>]*height="([^"]*)"[^>]*>(.*?)</foreignObject>'
$cleanedContent = $cleanedContent -replace $edgeLabelPattern, {
    param($match)
    
    $width = $matches[1]
    $height = $matches[2]
    $foreignObjectContent = $matches[3]
    
    # Extract text from foreignObject
    $text = Extract-TextFromForeignObject $foreignObjectContent
    
    if ($text -ne "") {
        # For edge labels, we need to find the parent transform
        # This is a simplified approach - may need adjustment
        return "<text text-anchor=`"middle`" font-family=`"Arial, sans-serif`" font-size=`"10`" fill=`"black`">$text</text>"
    }
    
    return $match
}

# Write the cleaned content to output file
$cleanedContent | Set-Content -Path $OutputFile -Encoding UTF8

Write-Host "SVG cleaning completed!"
Write-Host "Cleaned file saved to: $OutputFile"
