$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot
$build = Join-Path $project 'build'
$binary = Join-Path $build 'test_sieve.exe'
$compiler = (Get-Command g++ -CommandType Application -ErrorAction Stop).Source

New-Item -ItemType Directory -Force -Path $build | Out-Null
& $compiler -std=c++17 -O2 -fopenmp -Wall -Wextra (
    Join-Path $project 'test/test_sieve.cpp'
) (Join-Path $project 'src/sieve_basic.cpp') (Join-Path $project 'src/sieve_seq.cpp') `
    (Join-Path $project 'src/sieve_omp.cpp') -o $binary
if ($LASTEXITCODE -ne 0) {
    exit $LASTEXITCODE
}

# Ensure the MinGW runtime DLLs are available to the test executable.
$originalPath = $env:Path
try {
    $env:Path = (Split-Path -Parent $compiler) + [IO.Path]::PathSeparator + $originalPath
    & $binary
    $testExit = $LASTEXITCODE
} finally {
    $env:Path = $originalPath
}
exit $testExit
