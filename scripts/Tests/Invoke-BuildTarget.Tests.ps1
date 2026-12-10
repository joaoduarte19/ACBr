$ErrorActionPreference = "Stop"
$wrapper = (Resolve-Path (Join-Path $PSScriptRoot "..\Invoke-BuildTarget.ps1")).Path
$repo = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$shell = (Get-Command powershell.exe).Source
$root = Join-Path "$repo\scripts" (".build-tests-" + [guid]::NewGuid().ToString("N"))
$tools = Join-Path $root "tools with spaces"
$projects = Join-Path $root "projects"
$output = Join-Path $root "output"
$script:count = 0

function Assert-True([bool]$condition, [string]$message) {
    $script:count++
    if (-not $condition) { throw "Falha: $message`n$script:lastOutput" }
}
function Invoke-Wrapper([string[]]$arguments) {
    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $text = & $shell -NoProfile -ExecutionPolicy Bypass -File $wrapper @arguments 2>&1 | Out-String
    $exitCode = $LASTEXITCODE
    $ErrorActionPreference = $previousPreference
    $script:lastOutput = $text
    [pscustomobject]@{ ExitCode = $exitCode; Output = $text }
}
function Write-Json([string]$path, $value) {
    $value | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $path -Encoding UTF8
    $path
}

New-Item -ItemType Directory -Path $tools, $projects, $output -Force | Out-Null
$successExe = $env:ComSpec
$failureExe = Join-Path $env:SystemRoot "System32\findstr.exe"
$fakeLaz = Join-Path $tools "fake-lazbuild.cmd"
@"
@echo off
>"$tools\laz-args.txt" echo(%*
setlocal EnableDelayedExpansion
set "out="
set "project="
for %%A in (%*) do (
 set "arg=%%~A"
 if "!arg:~0,9!"=="--opt=-FE" set "out=!arg:~9!"
 if /I "%%~xA"==".lpi" if exist "%%~fA" set "project=%%~fA"
)
if not defined project exit /b 9
for %%P in ("!project!") do set "stem=%%~nP"
if /I "!stem!"=="fail-build" exit /b 7
set "target=!stem!"
if /I "!stem!"=="fail-test" set "target=testbad"
if /I "!stem!"=="missing-executable" set "target=missing"
if /I not "!stem!"=="missing-executable" if /I "!stem!"=="fail-test" copy /y "$failureExe" "$output\!target!\LAZ_A\!stem!.exe" >nul
if /I not "!stem!"=="missing-executable" if /I not "!stem!"=="fail-test" copy /y "$successExe" "$output\!target!\LAZ_A\!stem!.exe" >nul
if /I not "!stem!"=="missing-executable" if /I "!stem!"=="fail-test" copy /y "$failureExe" "$output\!target!\LAZ_B\!stem!.exe" >nul
if /I not "!stem!"=="missing-executable" if /I not "!stem!"=="fail-test" copy /y "$successExe" "$output\!target!\LAZ_B\!stem!.exe" >nul
exit /b 0
"@ | Set-Content $fakeLaz -Encoding ASCII
$rsvars = Join-Path $tools "rsvars.bat"
'@exit /b 0' | Set-Content $rsvars -Encoding ASCII
$fakeDcc = Join-Path $tools "fake-dcc.cmd"
@(('@>"' + $tools + '\dcc-args.txt" echo(%*'), '@exit /b 0') | Set-Content $fakeDcc -Encoding ASCII
$lazArgsFile = Join-Path $tools "laz-args.txt"
$dccArgsFile = Join-Path $tools "dcc-args.txt"
function Get-RecordedArguments([string]$path) { if (Test-Path $path) { (Get-Content -LiteralPath $path -Raw).Trim() } else { "" } }

$relative = "scripts\$([IO.Path]::GetFileName($root))\projects"
foreach ($file in @("first.lpi","second.lpi","fail-build.lpi","fail-test.lpi","missing-executable.lpi","first.dpr","second.dpr","mode.lpi","mode.dpr")) {
    "project" | Set-Content (Join-Path $projects $file)
}
$targets = @(
    @{ id="first"; compilers=@{ lazarus=@{path="$relative\first.lpi";run_after_build=$true}; delphi=@{path="$relative\first.dpr";run_after_build=$false} } },
    @{ id="second"; compilers=@{ lazarus=@{path="$relative\second.lpi";run_after_build=$false}; delphi=@{path="$relative\second.dpr";run_after_build=$false} } }
)
$targetsFile = Write-Json (Join-Path $root "targets.json") @{targets=$targets}
$environment = [ordered]@{
    LAZ_A=[ordered]@{runner="lazarus";lazbuild=$fakeLaz}
    EMPTY=[ordered]@{runner="unknown";compiler=" ";lazbuild=""}
    LAZ_B=[ordered]@{runner="lazarus";lazbuild=$fakeLaz}
}
$environmentFile = Write-Json (Join-Path $root "environment.json") @{compilers=$environment}
$common = @("-TargetsFile",$targetsFile,"-EnvironmentFile",$environmentFile,"-OutputDirectory",$output)

try {
    $result = Invoke-Wrapper (@("first","LAZ_A") + $common)
    Assert-True ($result.ExitCode -eq 0) "chamada posicional individual"
    Assert-True ($result.Output -match "BUILD_OK" -and $result.Output -match "TEST_OK" -and $result.Output -notmatch "SUMMARY") "interface individual"

    $result = Invoke-Wrapper (@("-TargetId","second","-AllCompilers") + $common)
    Assert-True ($result.ExitCode -eq 0) "TargetId/AllCompilers"
    Assert-True (([regex]::Matches($result.Output,"SUMMARY TARGET=second")).Count -eq 2 -and $result.Output -notmatch "EMPTY") "entradas vazias silenciosas"
    Assert-True ($result.Output -match "TEST=SKIPPED.*run_after_build = false") "motivo run_after_build"

    $result = Invoke-Wrapper (@("-AllTargets","-Compiler","LAZ_A","-SkipRun") + $common)
    Assert-True ($result.ExitCode -eq 0 -and ([regex]::Matches($result.Output,"SUMMARY TARGET=")).Count -eq 2) "AllTargets/Compiler"
    Assert-True ($result.Output -match "TEST=SKIPPED.*SkipRun") "motivo SkipRun"

    $all = Invoke-Wrapper (@("-AllTargets","-AllCompilers","-SkipRun") + $common)
    Assert-True ($all.ExitCode -eq 0 -and ([regex]::Matches($all.Output,"SUMMARY TARGET=")).Count -eq 4) "AllTargets/AllCompilers"
    $p1=$all.Output.IndexOf("TARGET=first"); $p2=$all.Output.IndexOf("TARGET=first",$p1+1); $p3=$all.Output.IndexOf("TARGET=second"); $p4=$all.Output.IndexOf("TARGET=second",$p3+1)
    Assert-True ($p1 -lt $p2 -and $p2 -lt $p3 -and $p3 -lt $p4) "ordem alvo externo e compilador interno"
    $logs = [regex]::Matches($all.Output,'BUILD_STDOUT_LOG=(.+)') | ForEach-Object {$_.Groups[1].Value.Trim()}
    Assert-True (($logs|Select-Object -Unique).Count -eq 4) "logs unicos"

    $failureTargets = Write-Json (Join-Path $root "failures.json") @{targets=@(
        @{id="bad";compilers=@{lazarus=@{path="$relative\fail-build.lpi";run_after_build=$true}}},
        @{id="testbad";compilers=@{lazarus=@{path="$relative\fail-test.lpi";run_after_build=$true}}},
        @{id="missing";compilers=@{lazarus=@{path="$relative\missing-executable.lpi";run_after_build=$true}}},
        $targets[1]
    )}
    $result = Invoke-Wrapper @("-AllTargets","-Compiler","LAZ_A","-TargetsFile",$failureTargets,"-EnvironmentFile",$environmentFile,"-OutputDirectory",$output)
    Assert-True ($result.ExitCode -eq 1) "codigo agregado"
    Assert-True ($result.Output -match "TARGET=bad.*BUILD=FAIL.*EXIT_CODE=7") "codigo real do build"
    Assert-True ($result.Output -match "TARGET=testbad.*BUILD=OK TEST=FAIL EXIT_CODE=2") "codigo real do teste"
    Assert-True ($result.Output -match "TARGET=missing.*BUILD=OK TEST=FAIL EXIT_CODE=1.*Executavel esperado") "falha depois do build"
    Assert-True ($result.Output -match "TARGET=second.*BUILD=OK") "continua depois das falhas"

    $singleFailure = Invoke-Wrapper @("bad","LAZ_A","-TargetsFile",$failureTargets,"-EnvironmentFile",$environmentFile,"-OutputDirectory",$output)
    Assert-True ($singleFailure.ExitCode -eq 7 -and $singleFailure.Output -match "BUILD_FAIL") "codigo e marcador individual de build"
    Assert-True ($singleFailure.Output -notmatch "SUMMARY") "falha individual nao exibe resumo"
    $singleException = Invoke-Wrapper @("missing","LAZ_A","-TargetsFile",$failureTargets,"-EnvironmentFile",$environmentFile,"-OutputDirectory",$output)
    Assert-True ($singleException.ExitCode -eq 1 -and $singleException.Output -match "Executavel esperado nao encontrado") "erro individual preservado"

    $spacedProjects = Join-Path $root "projects with spaces"
    New-Item -ItemType Directory -Path $spacedProjects -Force | Out-Null
    "project" | Set-Content (Join-Path $spacedProjects "spaced.lpi")
    $spacedTargets = Write-Json (Join-Path $root "spaced.json") @{targets=@(
        @{id="spaced";compilers=@{lazarus=@{path="scripts\$([IO.Path]::GetFileName($root))\projects with spaces\spaced.lpi";run_after_build=$true}}}
    )}
    $result = Invoke-Wrapper @("spaced","LAZ_A","-TargetsFile",$spacedTargets,"-EnvironmentFile",$environmentFile,"-OutputDirectory",$output)
    Assert-True ($result.ExitCode -eq 0 -and $result.Output -match "BUILD_OK" -and $result.Output -match "TEST_OK") "projeto Lazarus em pasta com espacos"

    $invalidEnvironment = Write-Json (Join-Path $root "invalid.json") @{compilers=[ordered]@{
        INVALID=@{runner="other";compiler=$fakeDcc}; LAZ_A=@{runner="lazarus";lazbuild=$fakeLaz}
    }}
    $result = Invoke-Wrapper @("-TargetId","second","-AllCompilers","-TargetsFile",$targetsFile,"-EnvironmentFile",$invalidEnvironment,"-OutputDirectory",$output)
    Assert-True ($result.ExitCode -eq 1 -and $result.Output -match "TARGET=- COMPILER=INVALID BUILD=NOT_RUN") "runner invalido separado"
    Assert-True ($result.Output -match "COMPILER=LAZ_A.*BUILD=OK") "runner valido ainda executado"

    $missingToolEnvironment = Write-Json (Join-Path $root "missing-tool.json") @{compilers=[ordered]@{
        MISSING=@{runner="lazarus";lazbuild=(Join-Path $root "absent.exe")}; LAZ_A=@{runner="lazarus";lazbuild=$fakeLaz}
    }}
    $result = Invoke-Wrapper @("-TargetId","second","-AllCompilers","-TargetsFile",$targetsFile,"-EnvironmentFile",$missingToolEnvironment,"-OutputDirectory",$output)
    Assert-True ($result.ExitCode -eq 1 -and $result.Output -match "COMPILER=MISSING BUILD=NOT_RUN.*nao encontrado") "caminho inexistente e falha individual"
    Assert-True ($result.Output -match "COMPILER=LAZ_A.*BUILD=OK") "caminho inexistente nao interrompe o lote"

    $emptyEnvironment = Write-Json (Join-Path $root "empty.json") @{compilers=@{EMPTY=@{runner="lazarus";lazbuild=" "}}}
    $result = Invoke-Wrapper @("-TargetId","first","-AllCompilers","-TargetsFile",$targetsFile,"-EnvironmentFile",$emptyEnvironment)
    Assert-True ($result.ExitCode -eq 1 -and $result.Output -match "Nenhum compilador") "zero compiladores"

    $delphiEnvironment = Write-Json (Join-Path $root "delphi.json") @{compilers=@{DELPHI=@{runner="delphi";compiler="";rsvars=$rsvars;includePaths=@();unitPaths=@();namespaces=@()}}}
    $result = Invoke-Wrapper @("second","DELPHI","-TargetsFile",$targetsFile,"-EnvironmentFile",$delphiEnvironment,"-OutputDirectory",$output,"-DelphiCompilerPath",$fakeDcc)
    Assert-True ($result.ExitCode -eq 0 -and $result.Output -match "BUILD_OK") "override individual com ambiente vazio"

    # build_mode: Lazarus recebe --build-mode; dcc32 recebe defines e opcoes do modo
    $modeOptions = @{ ConsoleRelease = @{ compiler_defines = @("CI","RELEASE"); compiler_options = @('-$O+','-$R+','-$O+','-V') } }
    $modeTargets = Write-Json (Join-Path $root "modes.json") @{targets=@(
        @{id="mode";compilers=@{
            lazarus=@{path="$relative\mode.lpi";run_after_build=$false;build_mode="ConsoleRelease"}
            delphi=@{path="$relative\mode.dpr";run_after_build=$false;compiler_defines=@("NOGUI","CI");build_mode="ConsoleRelease";build_mode_options=$modeOptions}
        }},
        @{id="nomode";compilers=@{
            lazarus=@{path="$relative\mode.lpi";run_after_build=$false}
            delphi=@{path="$relative\mode.dpr";run_after_build=$false;compiler_defines=@("NOGUI","CI")}
        }},
        @{id="norules";compilers=@{delphi=@{path="$relative\mode.dpr";run_after_build=$false;build_mode="Debug";build_mode_options=$modeOptions}}},
        @{id="badtype";compilers=@{delphi=@{path="$relative\mode.dpr";run_after_build=$false;build_mode=5}}},
        @{id="emptyitem";compilers=@{delphi=@{path="$relative\mode.dpr";run_after_build=$false;build_mode="X";build_mode_options=@{X=@{compiler_defines=@("A","")}}}}},
        @{id="badoption";compilers=@{delphi=@{path="$relative\mode.dpr";run_after_build=$false;build_mode="X";build_mode_options=@{X=@{compiler_options=@('-$O+ & del x')}}}}},
        @{id="badentry";compilers=@{delphi=@{path="$relative\mode.dpr";run_after_build=$false;build_mode="X";build_mode_options=@{X="x"}}}},
        @{id="scalardefines";compilers=@{delphi=@{path="$relative\mode.dpr";run_after_build=$false;build_mode="X";build_mode_options=@{X=@{compiler_defines="A"}}}}},
        @{id="badname";compilers=@{lazarus=@{path="$relative\mode.lpi";run_after_build=$false;build_mode="Foo\"}}},
        @{id="lazignores";compilers=@{lazarus=@{path="$relative\mode.lpi";run_after_build=$false;build_mode="Custom";build_mode_options=@{Other=@{}}}}}
    )}
    $modeEnvironment = Write-Json (Join-Path $root "modes-env.json") @{compilers=[ordered]@{
        LAZ_A=[ordered]@{runner="lazarus";lazbuild=$fakeLaz}
        DCC_A=[ordered]@{runner="delphi";compiler=$fakeDcc;rsvars=$rsvars;includePaths=@();unitPaths=@();namespaces=@()}
    }}
    $modeCommon = @("-TargetsFile",$modeTargets,"-EnvironmentFile",$modeEnvironment,"-OutputDirectory",$output)

    # .lps com outro modo ativo nao deve influenciar o modo enviado
    '<CONFIG><ProjectSession><BuildModes Active="Debug"/></ProjectSession></CONFIG>' | Set-Content (Join-Path $projects "mode.lps")
    $result = Invoke-Wrapper (@("mode","LAZ_A") + $modeCommon)
    $lazArgs = Get-RecordedArguments $lazArgsFile
    Assert-True ($result.ExitCode -eq 0 -and $result.Output -match "BUILD_MODE=ConsoleRelease") "BUILD_MODE na chamada individual"
    Assert-True (([regex]::Matches($lazArgs,'--build-mode=ConsoleRelease')).Count -eq 1) "Lazarus recebe um unico --build-mode"
    Assert-True ($lazArgs -match '--no-write-project' -and $lazArgs -match '--opt=-FE' -and $lazArgs -match 'mode\.lpi') "Lazarus preserva argumentos atuais"
    Remove-Item (Join-Path $projects "mode.lps")

    $result = Invoke-Wrapper (@("nomode","LAZ_A") + $modeCommon)
    $lazArgs = Get-RecordedArguments $lazArgsFile
    Assert-True ($result.ExitCode -eq 0 -and $lazArgs -notmatch '--build-mode' -and $result.Output -notmatch "BUILD_MODE") "Lazarus sem modo nao envia --build-mode"

    $result = Invoke-Wrapper (@("lazignores","LAZ_A") + $modeCommon)
    Assert-True ($result.ExitCode -eq 0 -and (Get-RecordedArguments $lazArgsFile) -match '--build-mode=Custom') "Lazarus ignora build_mode_options"

    $result = Invoke-Wrapper (@("mode","DCC_A") + $modeCommon)
    $dccArgs = Get-RecordedArguments $dccArgsFile
    Assert-True ($result.ExitCode -eq 0 -and $result.Output -match "BUILD_MODE=ConsoleRelease") "Delphi com modo compila"
    Assert-True ($dccArgs -match '-DNOGUI;CI;RELEASE(\s|$)') "defines base e do modo sem duplicatas"
    Assert-True (([regex]::Matches($dccArgs,'-\$O\+')).Count -eq 1 -and $dccArgs -match '-\$R\+' -and $dccArgs -match '(^|\s)-V(\s|$)') "opcoes do modo sem duplicatas"
    Assert-True ($dccArgs -match '\s-V\s.*mode\.dpr"$') "opcoes antes do projeto"

    $result = Invoke-Wrapper (@("nomode","DCC_A") + $modeCommon)
    $dccArgs = Get-RecordedArguments $dccArgsFile
    $noModeOutput = Join-Path $output "nomode\DCC_A"
    $expectedArgs = '-DNOGUI;CI -E"' + $noModeOutput + '" -N"' + $noModeOutput + '" "' + (Join-Path $projects "mode.dpr") + '"'
    Assert-True ($result.ExitCode -eq 0 -and $dccArgs -ceq $expectedArgs) "Delphi sem modo mantem a linha atual: $dccArgs"

    Remove-Item $dccArgsFile -Force
    $result = Invoke-Wrapper (@("norules","DCC_A") + $modeCommon)
    Assert-True ($result.ExitCode -eq 1 -and $result.Output -match "alvo 'norules', runner 'delphi', modo 'Debug'") "modo Delphi sem regras identifica alvo, runner e modo"
    Assert-True (-not (Test-Path $dccArgsFile)) "modo Delphi sem regras falha antes do compilador"

    $result = Invoke-Wrapper (@("-AllTargets","-Compiler","DCC_A") + $modeCommon)
    Assert-True ($result.ExitCode -eq 1) "codigo agregado com cadastro invalido"
    Assert-True ($result.Output -match "TARGET=mode .*BUILD=OK.*BUILD_MODE=ConsoleRelease") "resumo com modo"
    Assert-True ($result.Output -match "TARGET=nomode .*BUILD=OK.*BUILD_MODE=- ") "resumo sem modo"
    Assert-True ($result.Output -match "TARGET=norules .*BUILD=NOT_RUN.*sem regras") "resumo modo sem regras"
    Assert-True ($result.Output -match "TARGET=badtype .*BUILD=NOT_RUN.*build_mode invalido") "build_mode com tipo invalido"
    Assert-True ($result.Output -match "TARGET=emptyitem .*BUILD=NOT_RUN.*array de textos nao vazios") "array com item vazio"
    Assert-True ($result.Output -match "TARGET=badoption .*BUILD=NOT_RUN.*nao suportada") "opcao nao permitida"
    Assert-True ($result.Output -match "TARGET=badentry .*BUILD=NOT_RUN.*deve ser um objeto") "entrada do modo com tipo invalido"
    Assert-True ($result.Output -match "TARGET=scalardefines .*BUILD=NOT_RUN.*array de textos") "defines fora de array"
    foreach ($invalidTarget in @("badtype","emptyitem","badoption","badentry","scalardefines")) {
        if (Test-Path $dccArgsFile) { Remove-Item $dccArgsFile -Force }
        $result = Invoke-Wrapper (@($invalidTarget,"DCC_A") + $modeCommon)
        Assert-True ($result.ExitCode -eq 1 -and -not (Test-Path $dccArgsFile)) "cadastro invalido nao inicia o dcc32: $invalidTarget"
    }
    Remove-Item $lazArgsFile -Force
    $result = Invoke-Wrapper (@("badname","LAZ_A") + $modeCommon)
    Assert-True ($result.ExitCode -eq 1 -and $result.Output -match "build_mode invalido" -and -not (Test-Path $lazArgsFile)) "nome de modo com barra invertida"

    # rsvars opcional (Delphi 7); configurado e inexistente continua sendo erro
    $noRsvars = Write-Json (Join-Path $root "no-rsvars.json") @{compilers=@{D7=@{runner="delphi";compiler=$fakeDcc;rsvars="";includePaths=@();unitPaths=@();namespaces=@()}}}
    $spacedOutput = Join-Path $root "output with spaces"
    $result = Invoke-Wrapper @("mode","D7","-TargetsFile",$modeTargets,"-EnvironmentFile",$noRsvars,"-OutputDirectory",$spacedOutput)
    $dccArgs = Get-RecordedArguments $dccArgsFile
    Assert-True ($result.ExitCode -eq 0 -and $result.Output -match "BUILD_OK") "Delphi sem rsvars compila"
    $expectedOutput = Join-Path $spacedOutput "mode\D7"
    $expectedArgs = '-DNOGUI;CI;RELEASE -E"' + $expectedOutput + '" -N"' + $expectedOutput + '" -$O+ -$R+ -V "' + (Join-Path $projects "mode.dpr") + '"'
    Assert-True ($dccArgs -ceq $expectedArgs) "Delphi sem rsvars preserva as aspas dos argumentos: $dccArgs"
    $missingRsvars = Write-Json (Join-Path $root "missing-rsvars.json") @{compilers=@{D7=@{runner="delphi";compiler=$fakeDcc;rsvars=(Join-Path $root "absent.bat");includePaths=@();unitPaths=@();namespaces=@()}}}
    $result = Invoke-Wrapper @("nomode","D7","-TargetsFile",$modeTargets,"-EnvironmentFile",$missingRsvars,"-OutputDirectory",$output)
    Assert-True ($result.ExitCode -eq 1 -and $result.Output -match "rsvars.bat nao encontrado") "rsvars configurado e inexistente"

    foreach ($args in @(
        @("-Compiler","LAZ_A"), @("-TargetId","first"),
        @("-TargetId","first","-AllTargets","-Compiler","LAZ_A"),
        @("-TargetId","first","-Compiler","LAZ_A","-AllCompilers"),
        @("-TargetId","first","-AllCompilers","-LazbuildPath",$fakeLaz)
    )) {
        $result = Invoke-Wrapper ($args + $common)
        Assert-True ($result.ExitCode -eq 1) "selecao invalida"
    }
    $result = Invoke-Wrapper (@("-TargetId","unknown","-Compiler","LAZ_A") + $common)
    Assert-True ($result.ExitCode -eq 1 -and $result.Output -match "Target nao encontrado") "alvo inexistente"
    $badJson = Join-Path $root "bad.json"; '{' | Set-Content $badJson
    $result = Invoke-Wrapper @("-AllTargets","-Compiler","LAZ_A","-TargetsFile",$badJson,"-EnvironmentFile",$environmentFile)
    Assert-True ($result.ExitCode -eq 1 -and $result.Output -match "JSON de alvos invalido") "JSON invalido"
    Write-Host "PASS: $script:count assertions"
}
finally {
    if (Test-Path $root) { Remove-Item $root -Recurse -Force }
}
