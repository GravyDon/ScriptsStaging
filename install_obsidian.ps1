# PowerShell script to install Obsidian and configure plugins on Windows

function Test-Administrator {
    $currentPrincipal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    return $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Install-Obsidian-Windows {
    Write-Output "Installing Obsidian for Windows..."
    if (-Not (Get-Command choco -ErrorAction SilentlyContinue)) {
        Write-Output "Chocolatey is not installed. Installing Chocolatey..."
        Set-ExecutionPolicy Bypass -Scope Process -Force;
        [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072;
        $script = (New-Object System.Net.WebClient).DownloadString('https://chocolatey.org/install.ps1')
        Invoke-Command -ScriptBlock ([ScriptBlock]::Create($script))
    }
    Write-Output "Downloading Obsidian installer..."
    Invoke-WebRequest -Uri "https://github.com/obsidianmd/obsidian-releases/releases/download/v1.12.7/Obsidian-1.12.7.exe" -OutFile "ObsidianInstaller.exe"

    # Check if the installer was downloaded
    if (Test-Path "ObsidianInstaller.exe") {
        Write-Output "Running Obsidian installer..."
        $startProcess = Start-Process -FilePath .\ObsidianInstaller.exe -ArgumentList "/S" -PassThru -Wait
        Write-Output "Installer exit code: $($startProcess.ExitCode)"

        # Check for Obsidian executable in possible installation paths
        $obsidianPaths = @(
            "C:\Program Files\Obsidian\Obsidian.exe",
            "$env:LOCALAPPDATA\Programs\Obsidian\Obsidian.exe",
            "$env:LOCALAPPDATA\Obsidian\Obsidian.exe"
        )

        $obsidianInstalled = $false
        foreach ($path in $obsidianPaths) {
            if (Test-Path $path) {
                $obsidianInstalled = $true
                Write-Output "Obsidian found at $path"
                break
            }
        }

        if ($obsidianInstalled) {
            Write-Output "Obsidian installed successfully."
        } else {
            Write-Output "Obsidian installation failed."
            exit 1
        }
    } else {
        Write-Output "Failed to download Obsidian installer."
        exit 1
    }
}
function Install-Repo {
    if(Test-Path $HOME/Documents){
        cd $HOME/Documents
    }else{
        cd $HOME
    }
    # Kill Obsidian process if running
    $obsidianProcess = Get-Process -Name "Obsidian" -ErrorAction SilentlyContinue
    if ($obsidianProcess) {
        Stop-Process -Name "Obsidian" -Force
    }

    if(-Not (Test-IsGitInstalled)){
        #Install git
        choco install -y git.install
        refreshenv
    }

    #Initialize git repository
    git clone "https://github.com/GravyDon/Zero-to-Garden_Map.git"
    Write-Output "Repository Cloned!!!"

    #Open the vault!!
    cd .\Zero-to-Garden_Map
    Start-Process obsidian://choose-vault
    Write-Output "
          _              _                   _          _            _            _
        /\ \           / /\                /\ \       /\ \         /\ \         /\ \     _
       /  \ \         / /  \              /  \ \     /  \ \____   /  \ \       /  \ \   /\_\
      / /\ \_\       / / /\ \            / /\ \ \   / /\ \_____\ / /\ \ \     / /\ \ \_/ / /
     / / /\/_/      / / /\ \ \          / / /\ \_\ / / /\/___  // / /\ \_\   / / /\ \___/ /
    / / / ______   / / /  \ \ \        / / /_/ / // / /   / / // /_/_ \/_/  / / /  \/____/
   / / / /\_____\ / / /___/ /\ \      / / /__\/ // / /   / / // /____/\    / / /    / / /
  / / /  \/____ // / /_____/ /\ \    / / /_____// / /   / / // /\____\/   / / /    / / /
 / / /_____/ / // /_________/\ \ \  / / /\ \ \  \ \ \__/ / // / /______  / / /    / / /
/ / /______\/ // / /_       __\ \_\/ / /  \ \ \  \ \___\/ // / /_______\/ / /    / / /
\/___________/ \_\___\     /____/_/\/_/    \_\/   \/_____/ \/__________/\/_/     \/_/
        _   _         _                   _
       /\_\/\_\ _    / /\                /\ \
      / / / / //\_\ / /  \              /  \ \
     /\ \/ \ \/ / // / /\ \            / /\ \ \
    /  \____\__/ // / /\ \ \          / / /\ \_\
   / /\/________// / /  \ \ \        / / /_/ / /
  / / /\/_// / // / /___/ /\ \      / / /__\/ /
 / / /    / / // / /_____/ /\ \    / / /_____/
/ / /    / / // /_________/\ \ \  / / /
\/_/    / / // / /_       __\ \_\/ / /
        \/_/ \_\___\     /____/_/\/_/
    "
    Write-Output "Welcome! To get started:
    >>> 1. Open obsidian
    >>> Choose to open a vault from an existing folder
    >>> Choose the folder in your Documents directory labeled Zero-to-Garden_Map
    >>> ENJOY!!!
    "
}

function Test-IsGitInstalled{
    #Need to test this
    $32BitPrograms = Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*
    $64BitPrograms = Get-ItemProperty     HKLM:\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*
    $programsWithGitInName = ($32BitPrograms + $64BitPrograms) | Where-Object { $null -ne $_.DisplayName -and $_.Displayname.Contains('Git') }
    $isGitInstalled = $null -ne $programsWithGitInName
    return $isGitInstalled
}

if (-Not (Test-Administrator)) {
    Write-Output "This script needs to be run as an administrator. Re-launching with elevated privileges..."
    Start-Process -FilePath "powershell.exe" -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`"" -Verb RunAs
    exit
}

# Directly run Windows installation and plugin configuration
Install-Obsidian-Windows
Install-Repo
