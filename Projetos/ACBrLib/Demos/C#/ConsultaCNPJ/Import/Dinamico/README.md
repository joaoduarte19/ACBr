# ACBrLib.ConsultaCNPJ / ACBrLib.ConsultaCNPJMT – Build e publicação NuGet

Esta pasta contém os dois pacotes NuGet da ACBrLib ConsultaCNPJ (carga dinâmica):

| Pasta     | Projeto                  | Pacote            |
|-----------|--------------------------|-------------------|
| `ST/`     | `ACBrLib.ConsultaCNPJ.csproj` | `ACBrLib.ConsultaCNPJ` |
| `MT/`     | `ACBrLib.ConsultaCNPJMT.csproj` | `ACBrLib.ConsultaCNPJMT` |
| `Shared/` | código comum (linkado nos dois projetos) | – |

O script `build.cake` compila os dois projetos, incrementa a versão e publica os pacotes no nuget.org.
Ele funciona igual no **Windows** e no **Linux**, sem Mono e sem `nuget.exe`.

---

## 1. Pré-requisitos

- **SDK do .NET 8 ou superior** (`dotnet --list-sdks`).
  Os alvos `net452` e `netstandard2.0` não precisam do .NET Framework instalado: os *reference assemblies* vêm do NuGet.
- Acesso à internet (restore no nuget.org).
- Para publicar: variável de ambiente **`NUGET_APIKEY`** com a chave do nuget.org.

Não é necessário instalar o Cake globalmente nem usar o addin `Cake.Incubator`.

## 2. Restaurar o Cake (uma vez por máquina/clone)

O Cake é uma *ferramenta local*, declarada em `.config/dotnet-tools.json` (`cake.tool` 7.1.0).
Dentro desta pasta, execute:

```bash
dotnet tool restore
```

Se aparecer `dotnet-cake não encontrado`, `Could not execute because the specified command or file was not found`
ou algo parecido, é porque este passo não foi executado.

## 3. Executar

Sempre a partir **desta pasta** (`Import/Dinamico`):

### Linux (bash)

```bash
cd Import/Dinamico
dotnet tool restore            # se ainda não foi feito
export NUGET_APIKEY=<sua-chave>
dotnet cake
```

### Windows (PowerShell)

```powershell
cd Import\Dinamico
dotnet tool restore            # se ainda não foi feito
$env:NUGET_APIKEY = "<sua-chave>"
dotnet cake
```

### Windows (cmd)

```bat
cd Import\Dinamico
dotnet tool restore
set NUGET_APIKEY=<sua-chave>
dotnet cake
```

## 4. O que o script faz

Para **ST** e depois **MT**:

1. Lê a versão atual do csproj (`<Version>`).
2. Limpa `bin/Release/`.
3. Incrementa o terceiro número da versão (ex.: `1.0.40.0` → `1.0.41.0`).
4. `dotnet restore` e `dotnet build -c Release` com `IsPacking=true`.
5. **Grava a nova versão** no csproj (`Version`, `AssemblyVersion`, `FileVersion`).

Se os dois builds passarem, publica os pacotes de `ST/bin/Release/` e `MT/bin/Release/` com `dotnet nuget push`
(o `.snupkg` de símbolos vai junto automaticamente).

> **Atenção:** a versão é gravada no csproj logo após cada build. Se o ST compilar e o MT falhar,
> o ST já terá a versão incrementada. Confira o `<Version>` dos dois antes de rodar de novo.

### Argumentos opcionais

| Argumento          | Padrão    | Uso                                   |
|--------------------|-----------|---------------------------------------|
| `--configuration`  | `Release` | Configuração do build                 |
| `--dryrun`         | –         | Só valida o script, não executa nada  |

## 5. Testar só o build (sem publicar)

Rode **sem** a variável `NUGET_APIKEY`: os builds são feitos e o push falha de propósito com
`ApiKey não encontrada`, sem publicar nada.

```bash
# Linux
env -u NUGET_APIKEY dotnet cake
```
```powershell
# PowerShell
Remove-Item Env:NUGET_APIKEY -ErrorAction SilentlyContinue; dotnet cake
```
```bat
:: cmd (set com valor vazio remove a variável)
set NUGET_APIKEY=
dotnet cake
```

No Linux, use `env -u`. **Não** use `NUGET_APIKEY=` vazio: a variável continua existindo e o script tenta o push.

Lembre-se de que a versão no csproj é incrementada mesmo nesse teste.

## 6. `IsPacking` e a versão do ACBrLib.Core

Os csproj referenciam o `ACBrLib.Core` de duas formas:

- **Desenvolvimento** (abrir `ST/` ou `MT/` no IDE e compilar): `ProjectReference` para
  `../../../../Shared/ACBrLib.Core`, ou seja, o código-fonte local.
- **Empacotamento** (`build.cake`, com `IsPacking=true`): `PackageReference` para o **pacote publicado** no nuget.org:

  ```xml
  <PackageReference Include="ACBrLib.Core" Version="[1.2.53,)" />
  ```

O NuGet resolve sempre a **menor** versão que atende ao intervalo. Por isso, **sempre que o `Shared`
passar a usar algo novo do ACBrLib.Core**:

1. Publique o novo ACBrLib.Core no nuget.org.
2. Atualize o `Version="[x.y.z,)"` **nos dois csproj** (ST e MT).

Se isso for esquecido, compila no IDE mas falha no cake.

## 7. Erros comuns

| Erro | Causa | Solução |
|------|-------|---------|
| `CS0246: O nome do tipo ... não pode ser encontrado` (só no cake) | ACBrLib.Core publicado é mais antigo que o código do `Shared` | Seção 6: atualizar a versão do Core nos dois csproj |
| `MSB1006: Propriedade inválida` no projeto MT | Propriedades MSBuild acumuladas entre ST e MT (já corrigido no script) | Use o `build.cake` atual |
| `Could not locate executable nuget.exe` | Script antigo com `NuGetPush` (precisa de `nuget.exe`/Mono) | Use o `build.cake` atual (`DotNetNuGetPush`) |
| `dotnet-cake` não encontrado | Ferramenta local não restaurada | `dotnet tool restore` nesta pasta |
| `Projeto não encontrado em:` | Script executado fora desta pasta | `cd Import/Dinamico` antes de rodar |
| `409 Conflict` no push | Essa versão já existe no nuget.org | Ajuste o `<Version>` no csproj e rode de novo |
| `ApiKey não encontrada` | `NUGET_APIKEY` não definida | Defina a variável (seção 3), ou ignore se era só um teste |
