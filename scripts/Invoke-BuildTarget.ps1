[CmdletBinding()]
param(
    [Parameter(Position = 0)][string]$TargetId,
    [Parameter(Position = 1)][string]$Compiler,
    [switch]$AllTargets, [switch]$AllCompilers,
    [string]$TargetsFile, [string]$DelphiCompilerPath, [string]$LazbuildPath,
    [string]$EnvironmentFile, [string]$OutputDirectory, [switch]$SkipRun
)

$ErrorActionPreference = "Stop"
if (-not $TargetsFile) { $TargetsFile = Join-Path $PSScriptRoot "build-targets.json" }
if (-not $EnvironmentFile) { $EnvironmentFile = Join-Path $PSScriptRoot "build-environment.local.json" }

function Resolve-RepositoryPath {
    param([string]$Path, [string]$RepositoryRoot)
    if ([IO.Path]::IsPathRooted($Path) -or $Path.StartsWith('%')) { return $Path }
    return Join-Path $RepositoryRoot $Path
}

function Get-ExactConfiguration {
    param($Container, [string]$Id, [string]$Description)
    $property = $Container.PSObject.Properties | Where-Object { $_.Name -ceq $Id } | Select-Object -First 1
    if (-not $property) { throw "$Description nao encontrado: $Id" }
    return $property.Value
}

function Assert-ConfiguredPath {
    param([string]$Description, [AllowEmptyString()][string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path)) { throw "$Description nao foi configurado em $EnvironmentFile" }
    if (-not (Test-Path -LiteralPath $Path)) { throw "$Description nao encontrado: $Path" }
    return (Resolve-Path -LiteralPath $Path).Path
}

function Get-OutputExecutablePath {
    param([string]$ProjectPath, [string]$OutputDirectory)
    return Join-Path $OutputDirectory ([IO.Path]::GetFileNameWithoutExtension($ProjectPath) + ".exe")
}

function Get-PathWithoutSpaces {
    param([string]$Path)
    if ($Path -notmatch '\s') { return $Path }
    $fileSystem = New-Object -ComObject Scripting.FileSystemObject
    try { $shortPath = $fileSystem.GetFolder($Path).ShortPath }
    finally { [void][Runtime.InteropServices.Marshal]::ReleaseComObject($fileSystem) }
    if ([string]::IsNullOrWhiteSpace($shortPath) -or $shortPath -match '\s') {
        throw "O lazbuild requer um diretorio de saida sem espacos e nao foi possivel obter o caminho curto de: $Path"
    }
    return $shortPath
}

function ConvertTo-SafeFileNamePart {
    param([string]$Value)
    $invalid = [IO.Path]::GetInvalidFileNameChars()
    $safe = -join ($Value.ToCharArray() | ForEach-Object { if ($invalid -contains $_) { '_' } else { $_ } })
    if ([string]::IsNullOrWhiteSpace($safe)) { return "unnamed" }
    return $safe
}

function New-LogBasePath {
    param([string]$Target, [string]$CompilerId, [string]$Suffix)
    $directory = Join-Path $PSScriptRoot "..\logs"
    if (-not (Test-Path -LiteralPath $directory)) { New-Item -ItemType Directory -Path $directory | Out-Null }
    $safeTarget = ConvertTo-SafeFileNamePart $Target
    $safeCompiler = ConvertTo-SafeFileNamePart $CompilerId
    $unique = "{0:yyyyMMdd-HHmmss-fff}-{1}-{2}" -f (Get-Date), $PID, ([guid]::NewGuid().ToString('N').Substring(0, 8))
    return Join-Path $directory "$safeTarget-$safeCompiler-$Suffix-$unique"
}

function Get-OptionalStringArray {
    param($Container, [string]$Name, [string]$Description)
    $property = $Container.PSObject.Properties | Where-Object { $_.Name -ceq $Name } | Select-Object -First 1
    if (-not $property) { return @() }
    if (-not ($property.Value -is [array])) { throw "$Description deve ser um array de textos nao vazios" }
    $values = @($property.Value)
    foreach ($value in $values) {
        if (-not ($value -is [string]) -or [string]::IsNullOrWhiteSpace($value)) { throw "$Description deve ser um array de textos nao vazios" }
    }
    return $values
}

function Get-UniqueValues {
    param([string[]]$Values)
    $unique = New-Object System.Collections.Generic.List[string]
    foreach ($value in $Values) {
        if ([string]::IsNullOrWhiteSpace($value)) { continue }
        if (-not $unique.Contains($value)) { $unique.Add($value) }
    }
    return @($unique)
}

# Le build_mode/build_mode_options do runner do alvo e devolve o modo, os defines efetivos e as opcoes do dcc32.
# Sem build_mode, devolve apenas os defines incondicionais: a linha de comando fica igual a anterior.
function Get-BuildModeSettings {
    param($TargetCompiler, [string]$TargetId, [string]$Runner)
    $baseDefines = @($TargetCompiler.compiler_defines | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
    $settings = [pscustomobject]@{ Mode = ""; Defines = $baseDefines; Options = @() }
    $modeProperty = $TargetCompiler.PSObject.Properties | Where-Object { $_.Name -ceq "build_mode" } | Select-Object -First 1
    if (-not $modeProperty) { return $settings }
    $mode = $modeProperty.Value
    $context = "alvo '$TargetId', runner '$Runner'"
    if (-not ($mode -is [string]) -or [string]::IsNullOrWhiteSpace($mode) -or $mode -match '["%\\]') { throw "build_mode invalido no $context" }
    $settings.Mode = $mode
    if ($Runner -ne "delphi") { return $settings }
    $context = "$context, modo '$mode'"
    $optionsProperty = $TargetCompiler.PSObject.Properties | Where-Object { $_.Name -ceq "build_mode_options" } | Select-Object -First 1
    $modeOptions = $null
    if ($optionsProperty -and $optionsProperty.Value) {
        $modeOptions = ($optionsProperty.Value.PSObject.Properties | Where-Object { $_.Name -ceq $mode } | Select-Object -First 1).Value
    }
    if (-not $modeOptions) { throw "build_mode_options sem regras para o $context" }
    if (-not ($modeOptions -is [System.Management.Automation.PSCustomObject])) { throw "build_mode_options do $context deve ser um objeto" }
    $modeDefines = Get-OptionalStringArray $modeOptions "compiler_defines" "compiler_defines do $context"
    $options = Get-OptionalStringArray $modeOptions "compiler_options" "compiler_options do $context"
    foreach ($option in $options) {
        # Somente chaves comuns ao dcc32 do Delphi 7 ao atual: diretivas -$X+/-$X- e -V.
        if ($option -cnotmatch '^(-\$[A-Z][+-]|-V)$') { throw "Opcao de compilador nao suportada no $($context): $option" }
    }
    $settings.Defines = Get-UniqueValues ($baseDefines + $modeDefines)
    $settings.Options = Get-UniqueValues $options
    return $settings
}

function Invoke-Compiler {
    param([string]$Runner, [string]$ToolPath, [string]$ProjectPath, [string]$Target, [string]$CompilerId, $CompilerEnvironment, [string[]]$CompilerDefines, [string[]]$CompilerOptions, [string]$BuildMode, [string]$RepositoryRoot, [string]$OutputDirectory)
    $projectDirectory = Split-Path -Parent $ProjectPath
    $logBase = New-LogBasePath $Target $CompilerId "build"
    $stdoutLog = $logBase + ".out.log"
    $stderrLog = $logBase + ".err.log"
    switch ($Runner) {
        "delphi" {
            # rsvars.bat e opcional: o Delphi 7 nao possui esse arquivo
            $rsvarsPath = ""
            if (-not [string]::IsNullOrWhiteSpace($CompilerEnvironment.rsvars)) { $rsvarsPath = Assert-ConfiguredPath "rsvars.bat" $CompilerEnvironment.rsvars }
            $compilerPath = Assert-ConfiguredPath "Compilador Delphi" $ToolPath
            $includes = @($CompilerEnvironment.includePaths | ForEach-Object { Resolve-RepositoryPath $_ $RepositoryRoot })
            $units = @($CompilerEnvironment.unitPaths | ForEach-Object { Resolve-RepositoryPath $_ $RepositoryRoot })
            $defines = @($CompilerDefines | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
            $namespaces = @($CompilerEnvironment.namespaces | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
            $arguments = @()
            if ($defines.Count) { $arguments += '-D' + ($defines -join ';') }
            if ($namespaces.Count) { $arguments += '-NS"' + ($namespaces -join ';') + '"' }
            if ($includes.Count) { $arguments += '-I"' + ($includes -join ';') + '"' }
            if ($units.Count) { $arguments += '-U"' + ($units -join ';') + '"' }
            $arguments += '-E"' + $OutputDirectory + '"'
            $arguments += '-N"' + $OutputDirectory + '"'
            $arguments += @($CompilerOptions | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
            $arguments += '"' + $ProjectPath + '"'
            $command = '"' + $compilerPath + '" ' + ($arguments -join ' ')
            # Sem o "call" inicial, o cmd /c removeria a primeira e a ultima aspas do comando: o par externo preserva as originais
            if ($rsvarsPath) { $command = 'call "' + $rsvarsPath + '" >nul && ' + $command }
            else { $command = '"' + $command + '"' }
            $process = Start-Process -FilePath $env:ComSpec -ArgumentList @('/d', '/c', $command) -WorkingDirectory $projectDirectory -NoNewWindow -Wait -PassThru -RedirectStandardOutput $stdoutLog -RedirectStandardError $stderrLog
        }
        "lazarus" {
            $compilerOutputDirectory = Get-PathWithoutSpaces $OutputDirectory
            # Start-Process junta os argumentos com espacos sem aplicar aspas: o caminho do projeto precisa delas
            $lazbuildArguments = @('--no-write-project', ('--opt=-FE' + $compilerOutputDirectory))
            # Com build_mode, o modo vem do cadastro do alvo e nao do modo ativo gravado no .lps
            if (-not [string]::IsNullOrWhiteSpace($BuildMode)) { $lazbuildArguments += ('"--build-mode=' + $BuildMode + '"') }
            $lazbuildArguments += ('"' + $ProjectPath + '"')
            $process = Start-Process -FilePath $ToolPath -ArgumentList $lazbuildArguments -WorkingDirectory $projectDirectory -NoNewWindow -Wait -PassThru -RedirectStandardOutput $stdoutLog -RedirectStandardError $stderrLog
        }
        default { throw "Runner nao suportado no alvo: $Runner" }
    }
    return @{ ExitCode = $process.ExitCode; StdOutLog = $stdoutLog; StdErrLog = $stderrLog }
}

function New-ExecutionResult {
    param([string]$Target, [string]$CompilerId)
    return [pscustomobject]@{ Target = $Target; Compiler = $CompilerId; BuildMode = ""; Build = "NOT_RUN"; Test = "NOT_RUN"; ExitCode = 0; Reason = ""; BuildStdOutLog = ""; BuildStdErrLog = ""; TestStdOutLog = ""; TestStdErrLog = ""; ErrorRecord = $null }
}

function Invoke-TargetCompiler {
    param($Target, [string]$CompilerId, $CompilerEnvironment, [string]$RepositoryRoot, [string]$OutputRoot, [switch]$DoNotRun)
    $result = New-ExecutionResult $Target.id $CompilerId
    try {
        $runner = $CompilerEnvironment.runner
        if ([string]::IsNullOrWhiteSpace($runner)) { throw "Runner nao configurado no ambiente local para: $CompilerId" }
        $targetCompiler = Get-ExactConfiguration $Target.compilers $runner "Runner cadastrado para o alvo '$($Target.id)'"
        $buildMode = Get-BuildModeSettings $targetCompiler $Target.id $runner
        $result.BuildMode = $buildMode.Mode
        $projectPath = Join-Path $RepositoryRoot $targetCompiler.path
        if (-not (Test-Path -LiteralPath $projectPath)) { throw "Projeto nao encontrado: $projectPath" }
        $buildDirectory = Join-Path (Join-Path $OutputRoot $Target.id) $CompilerId
        if (-not (Test-Path -LiteralPath $buildDirectory)) { New-Item -ItemType Directory -Path $buildDirectory -Force | Out-Null }
        $executablePath = Get-OutputExecutablePath $projectPath $buildDirectory
        if (Test-Path -LiteralPath $executablePath) { Remove-Item -LiteralPath $executablePath -Force }
        $toolPath = switch ($runner) {
            "delphi" {
                if (-not [string]::IsNullOrWhiteSpace($DelphiCompilerPath)) { Assert-ConfiguredPath "Compilador Delphi informado" $DelphiCompilerPath }
                else { Assert-ConfiguredPath "Compilador Delphi ($CompilerId)" $CompilerEnvironment.compiler }
            }
            "lazarus" {
                if (-not [string]::IsNullOrWhiteSpace($LazbuildPath)) { Assert-ConfiguredPath "LazBuild informado" $LazbuildPath }
                else { Assert-ConfiguredPath "LazBuild ($CompilerId)" $CompilerEnvironment.lazbuild }
            }
            default { throw "Runner nao suportado no alvo: $runner" }
        }
        Write-Host "TARGET=$($Target.id)"
        Write-Host "COMPILER=$CompilerId"
        Write-Host "RUNNER=$runner"
        Write-Host "PROJECT=$projectPath"
        Write-Host "TOOL=$toolPath"
        Write-Host "OUTPUT_DIRECTORY=$buildDirectory"
        if ($buildMode.Mode) { Write-Host "BUILD_MODE=$($buildMode.Mode)" }
        $buildResult = Invoke-Compiler $runner $toolPath $projectPath $Target.id $CompilerId $CompilerEnvironment @($buildMode.Defines) @($buildMode.Options) $buildMode.Mode $RepositoryRoot $buildDirectory
        $result.BuildStdOutLog = $buildResult.StdOutLog
        $result.BuildStdErrLog = $buildResult.StdErrLog
        Write-Host "BUILD_STDOUT_LOG=$($result.BuildStdOutLog)"
        Write-Host "BUILD_STDERR_LOG=$($result.BuildStdErrLog)"
        if ($buildResult.ExitCode -ne 0) {
            $result.Build = "FAIL"; $result.ExitCode = $buildResult.ExitCode; $result.Reason = "Build falhou"
            Write-Host "BUILD_FAIL"
            return $result
        }
        $result.Build = "OK"
        Write-Host "BUILD_OK"
        if ($DoNotRun.IsPresent) { $result.Test = "SKIPPED"; $result.Reason = "SkipRun"; return $result }
        if (-not $targetCompiler.run_after_build) { $result.Test = "SKIPPED"; $result.Reason = "run_after_build = false"; return $result }
        if (-not (Test-Path -LiteralPath $executablePath)) { throw "Executavel esperado nao encontrado apos build: $executablePath" }
        $testBase = New-LogBasePath $Target.id $CompilerId "run"
        $result.TestStdOutLog = $testBase + ".out.log"
        $result.TestStdErrLog = $testBase + ".err.log"
        $runProcess = Start-Process -FilePath $executablePath -WorkingDirectory (Split-Path -Parent $executablePath) -NoNewWindow -Wait -PassThru -RedirectStandardOutput $result.TestStdOutLog -RedirectStandardError $result.TestStdErrLog
        Write-Host "TEST_STDOUT_LOG=$($result.TestStdOutLog)"
        Write-Host "TEST_STDERR_LOG=$($result.TestStdErrLog)"
        if ($runProcess.ExitCode -ne 0) {
            $result.Test = "FAIL"; $result.ExitCode = $runProcess.ExitCode; $result.Reason = "Teste falhou"
            Write-Host "TEST_FAIL"
            return $result
        }
        $result.Test = "OK"
        Write-Host "TEST_OK"
    }
    catch {
        $result.ExitCode = 1
        $result.Reason = $_.Exception.Message
        $result.ErrorRecord = $_
        if ($result.Build -eq "OK") { $result.Test = "FAIL" }
    }
    return $result
}

function Write-ExecutionSummary {
    param($Result)
    $reason = $Result.Reason
    if ([string]::IsNullOrWhiteSpace($reason)) { $reason = "-" }
    $mode = $Result.BuildMode
    if ([string]::IsNullOrWhiteSpace($mode)) { $mode = "-" }
    Write-Host "SUMMARY TARGET=$($Result.Target) COMPILER=$($Result.Compiler) BUILD=$($Result.Build) TEST=$($Result.Test) EXIT_CODE=$($Result.ExitCode) BUILD_MODE=$mode REASON=$reason"
}

if ([string]::IsNullOrWhiteSpace($TargetId) -eq (-not $AllTargets.IsPresent)) { throw "Informe exatamente uma opcao: TargetId ou AllTargets" }
if ([string]::IsNullOrWhiteSpace($Compiler) -eq (-not $AllCompilers.IsPresent)) { throw "Informe exatamente uma opcao: Compiler ou AllCompilers" }
if ($AllCompilers.IsPresent -and ((-not [string]::IsNullOrWhiteSpace($DelphiCompilerPath)) -or (-not [string]::IsNullOrWhiteSpace($LazbuildPath)))) {
    throw "DelphiCompilerPath e LazbuildPath nao podem ser usados com AllCompilers"
}
if (-not (Test-Path -LiteralPath $TargetsFile)) { throw "Arquivo de alvos nao encontrado: $TargetsFile" }
try { $targetsConfiguration = Get-Content -LiteralPath $TargetsFile -Raw | ConvertFrom-Json }
catch { throw "JSON de alvos invalido em $($TargetsFile): $($_.Exception.Message)" }
if (-not (Test-Path -LiteralPath $EnvironmentFile)) { throw "Arquivo de ambiente local nao encontrado: $EnvironmentFile. Copie build-environment.example.json e preencha os caminhos necessarios." }
try { $environment = Get-Content -LiteralPath $EnvironmentFile -Raw | ConvertFrom-Json }
catch { throw "JSON de ambiente invalido em $($EnvironmentFile): $($_.Exception.Message)" }

if ($AllTargets.IsPresent) {
    $selectedTargets = @($targetsConfiguration.targets)
    if ($selectedTargets.Count -eq 0) { throw "Nenhum alvo foi configurado em: $TargetsFile" }
} else {
    $selectedTarget = $targetsConfiguration.targets | Where-Object { $_.id -ceq $TargetId } | Select-Object -First 1
    if (-not $selectedTarget) { throw "Target nao encontrado em build-targets.json: $TargetId" }
    $selectedTargets = @($selectedTarget)
}

$selectedCompilers = @()
$invalidCompilers = @()
if ($AllCompilers.IsPresent) {
    foreach ($property in @($environment.compilers.PSObject.Properties)) {
        $configuration = $property.Value
        $hasCompiler = -not [string]::IsNullOrWhiteSpace($configuration.compiler)
        $hasLazbuild = -not [string]::IsNullOrWhiteSpace($configuration.lazbuild)
        if (-not $hasCompiler -and -not $hasLazbuild) { continue }
        $runner = $configuration.runner
        if ([string]::IsNullOrWhiteSpace($runner) -or (($runner -ne "delphi") -and ($runner -ne "lazarus"))) {
            $invalid = New-ExecutionResult "-" $property.Name
            $invalid.ExitCode = 1
            if ([string]::IsNullOrWhiteSpace($runner)) { $invalid.Reason = "Runner nao configurado no ambiente local para: $($property.Name)" }
            else { $invalid.Reason = "Runner nao suportado no alvo: $runner" }
            $invalidCompilers += $invalid
            continue
        }
        if (($runner -eq "delphi" -and -not $hasCompiler) -or ($runner -eq "lazarus" -and -not $hasLazbuild)) { continue }
        $selectedCompilers += [pscustomobject]@{ Id = $property.Name; Environment = $configuration }
    }
    if ($selectedCompilers.Count -eq 0 -and $invalidCompilers.Count -eq 0) { throw "Nenhum compilador com ferramenta configurada foi encontrado em: $EnvironmentFile" }
} else {
    $configuration = Get-ExactConfiguration $environment.compilers $Compiler "Compilador no ambiente local"
    $selectedCompilers = @([pscustomobject]@{ Id = $Compiler; Environment = $configuration })
}

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
if ([string]::IsNullOrWhiteSpace($OutputDirectory)) { $outputRoot = Join-Path $repoRoot "build-output" }
else { $outputRoot = Resolve-RepositoryPath $OutputDirectory $repoRoot }

$multipleMode = $AllTargets.IsPresent -or $AllCompilers.IsPresent
$results = @()
foreach ($target in $selectedTargets) {
    foreach ($selection in $selectedCompilers) {
        $results += Invoke-TargetCompiler $target $selection.Id $selection.Environment $repoRoot $outputRoot -DoNotRun:$SkipRun.IsPresent
    }
}
if (-not $multipleMode) {
    $result = $results[0]
    if ($result.ErrorRecord) { throw $result.ErrorRecord }
    exit $result.ExitCode
}
foreach ($result in $results) { Write-ExecutionSummary $result }
foreach ($invalid in $invalidCompilers) { Write-ExecutionSummary $invalid }
$hasFailure = @($results | Where-Object { $_.ExitCode -ne 0 }).Count -gt 0
if ($invalidCompilers.Count -gt 0 -or $results.Count -eq 0 -or $hasFailure) { exit 1 }
exit 0
