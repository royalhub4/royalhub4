# Simple HTTP Server for Lottery Website
# This script starts a simple HTTP server to serve the lottery website files

# Define the port to use
$port = 8080

# Create a listener
Write-Host "Starting HTTP server on port $port..."
Write-Host "Press Ctrl+C to stop the server"

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")

try {
    # Start the listener
    $listener.Start()
    Write-Host "Server started at http://localhost:$port/"
    Write-Host "Open your browser and navigate to http://localhost:$port/"
    
    # Keep the server running until manually stopped
    while ($listener.IsListening) {
        # Wait for a request
        $context = $listener.GetContext()
        
        # Get the request and response objects
        $request = $context.Request
        $response = $context.Response
        
        # Get the requested URL path
        $rawUrl = $request.RawUrl.TrimStart('/')
        
        # Default to index.html if no path is specified
        if ($rawUrl -eq "") {
            $rawUrl = "index.html"
        }
        
        # Convert URL path to file path
        $filePath = Join-Path -Path $PWD -ChildPath $rawUrl.Replace('/', '\')
        
        # Check if the file exists
        if (Test-Path -Path $filePath -PathType Leaf) {
            # Determine content type based on file extension
            $contentType = "text/plain"
            switch ([System.IO.Path]::GetExtension($filePath)) {
                ".html" { $contentType = "text/html" }
                ".css"  { $contentType = "text/css" }
                ".js"   { $contentType = "application/javascript" }
                ".json" { $contentType = "application/json" }
                ".png"  { $contentType = "image/png" }
                ".jpg"  { $contentType = "image/jpeg" }
                ".gif"  { $contentType = "image/gif" }
                ".svg"  { $contentType = "image/svg+xml" }
            }
            
            # Read the file content
            $content = [System.IO.File]::ReadAllBytes($filePath)
            
            # Set response headers
            $response.ContentType = $contentType
            $response.ContentLength64 = $content.Length
            
            # Write the content to the response
            $response.OutputStream.Write($content, 0, $content.Length)
        } else {
            # File not found - return 404
            $response.StatusCode = 404
            $notFoundMessage = "404 - File not found: $rawUrl"
            $content = [System.Text.Encoding]::UTF8.GetBytes($notFoundMessage)
            $response.ContentType = "text/plain"
            $response.ContentLength64 = $content.Length
            $response.OutputStream.Write($content, 0, $content.Length)
        }
        
        # Close the response
        $response.Close()
    }
} finally {
    # Stop the listener when done
    $listener.Stop()
    Write-Host "Server stopped"
}