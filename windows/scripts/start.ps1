# PowerShell script to configure and run GitHub Actions runner on Windows

$GH_OWNER = $env:GH_OWNER
$GH_REPOSITORY = $env:GH_REPOSITORY
$REG_TOKEN = $env:GH_REG_TOKEN
$RUNNER_VERSION = if ($env:RUNNER_VERSION) { $env:RUNNER_VERSION } else { "2.335.1" }
$RUNNER_PREFIX = if ($env:RUNNER_PREFIX) { $env:RUNNER_PREFIX } else { "windowsNode" }
$RUNNER_SUFFIX = -join ((48..57) + (97..102) | Get-Random -Count 8 | ForEach-Object { [char]$_ })
$RUNNER_NAME = "${RUNNER_PREFIX}-win_x64-${RUNNER_SUFFIX}"

# Create a folder under the drive root
$RUNNER_DIR = "C:\actions-runner"
if (-not (Test-Path $RUNNER_DIR)) {
    New-Item -ItemType Directory -Path $RUNNER_DIR -Force
}
Set-Location $RUNNER_DIR

# Download the latest runner package
$RUNNER_ZIP = "actions-runner-win-x64-${RUNNER_VERSION}.zip"
if (-not (Test-Path $RUNNER_ZIP)) {
    Invoke-WebRequest -Uri "https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/${RUNNER_ZIP}" -OutFile $RUNNER_ZIP
}

# Extract the installer
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::ExtractToDirectory("$RUNNER_DIR\$RUNNER_ZIP", "$RUNNER_DIR")

# Configure the runner
& .\config.cmd --unattended --url "https://github.com/${GH_OWNER}/${GH_REPOSITORY}" --token $REG_TOKEN --name $RUNNER_NAME

# Run it
& .\run.cmd
