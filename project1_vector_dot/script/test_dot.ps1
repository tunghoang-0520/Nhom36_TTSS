$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$build = Join-Path $project 'build'
$binary = Join-Path $build 'test_dot.exe'
$compiler = (Get-Command g++ -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source

New-Item -ItemType Directory -Force -Path $build | Out-Null
& $compiler -std=c++17 -O3 -Wall -Wextra -DNDEBUG -fopenmp (
    Join-Path $project 'test/test_dot.cpp'
) (Join-Path $project 'src/dot_seq.cpp') (Join-Path $project 'src/dot_omp.cpp') -o $binary
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

# Ensure the MinGW runtime DLLs are discoverable by the test executable.
$originalPath = $env:Path
try {
    $env:Path = (Split-Path -Parent $compiler) + [IO.Path]::PathSeparator + $originalPath
    & $binary
    $testExit = $LASTEXITCODE
} finally {
    $env:Path = $originalPath
}
exit $testExit
