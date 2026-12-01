@echo off
setlocal enabledelayedexpansion

set "PROJECT_NAME=%~1"
if "%PROJECT_NAME%"=="" set "PROJECT_NAME=ts-project"

if exist "%PROJECT_NAME%" (
    echo Error: "%PROJECT_NAME%" already exists.
    exit /b 1
)

echo Creating project directory "%PROJECT_NAME%"...
mkdir "%PROJECT_NAME%" || exit /b 1
cd /d "%PROJECT_NAME%" || exit /b 1

echo Initializing npm package...
call npm init -y >nul || exit /b 1

echo Installing TypeScript as a dev dependency...
call npm install typescript --save-dev || exit /b 1

echo Generating tsconfig.json...
call npx tsc --init >nul || exit /b 1

echo Configuring rootDir and outDir in tsconfig.json...
powershell -NoProfile -Command ^
  "$p = 'tsconfig.json';" ^
  "$raw = Get-Content -Raw -Path $p;" ^
  "$lines = $raw -split \"`r?`n\";" ^
  "$out = New-Object System.Collections.Generic.List[string];" ^
  "$doneRoot = $false; $doneOut = $false;" ^
  "foreach ($line in $lines) {" ^
  "  if (-not $doneRoot -and $line -match '^\s*//\s*\"rootDir\"\s*:') {" ^
  "    $out.Add('    \"rootDir\": \"./src\",');" ^
  "    $doneRoot = $true;" ^
  "  } elseif (-not $doneOut -and $line -match '^\s*//\s*\"outDir\"\s*:') {" ^
  "    $out.Add('    \"outDir\": \"./dist\",');" ^
  "    $doneOut = $true;" ^
  "  } else {" ^
  "    $out.Add($line);" ^
  "  }" ^
  "}" ^
  "if (-not $doneRoot -or -not $doneOut) {" ^
  "  $json = $raw -replace '(?m)^\s*//.*$', '';" ^
  "  $obj = $json | ConvertFrom-Json;" ^
  "  if (-not $obj.compilerOptions) { $obj | Add-Member -NotePropertyName compilerOptions -NotePropertyValue (@{}) }" ^
  "  $obj.compilerOptions.rootDir = './src';" ^
  "  $obj.compilerOptions.outDir = './dist';" ^
  "  ($obj | ConvertTo-Json -Depth 10) | Set-Content -Path $p -Encoding UTF8;" ^
  "} else {" ^
  "  ($out -join \"`r`n\") | Set-Content -Path $p -Encoding UTF8;" ^
  "}"

echo Creating src/index.ts...
mkdir src || exit /b 1
(
echo const greeting: string = "Hello, TypeScript!";
echo console.log^(greeting^);
) > src\index.ts

echo Building project with tsc...
call npx tsc || exit /b 1

echo.
echo Ready! Run your compiled output with:
echo   cd %CD%
echo   node dist\index.js
endlocal