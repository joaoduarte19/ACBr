# ACBrLibNFSe Mono

`ACBrLib.NFSeMono` é a implementação **estática** (P/Invoke via `[DllImport]`) da ACBrLibNFSe **MT** para .NET 8.
Ela é uma alternativa à implementação dinâmica (`Dinamico/MT`, que carrega a biblioteca em tempo de execução via `ACBrLibHandleBase`).

> Esta classe foi feita para uso em Linux. Por isso os arquivos deste projeto usam quebra de linha **LF**.

## Estrutura

| Arquivo | Descrição |
|---|---|
| `ACBrLibNFSeMT.cs` | Classe de alto nível `ACBrLibNFSeMT` (`ACBrLibBase`, `IACBrLibNFSe`, `IDisposable`). |
| `ACBrLibNFSeBridgeMT.cs` | Bridge com as funções nativas `NFSE_*` e o resolvedor da biblioteca nativa. |

A interface `IACBrLibNFSe` e a classe `ACBrNFSeConfig` vêm do pacote NuGet `ACBrLib.NFSeMT`.
O código-fonte delas está em `Dinamico/Shared`.

## Pré-requisitos

- [.NET SDK 8](https://dotnet.microsoft.com/download) ou superior.
- Acesso ao nuget.org para restaurar as dependências:
  - `ACBrLib.NFSeMT` 1.0.20
  - `ACBrLib.Core` 1.2.51 (dependência transitiva)
- Para executar, a biblioteca nativa **MT** da ACBrLibNFSe na mesma arquitetura do processo (32 ou 64 bits):

| Plataforma | Arquivo |
|---|---|
| Linux | `libacbrnfse64.so` / `libacbrnfse32.so` |
| Windows | `ACBrNFSe64.dll` / `ACBrNFSe32.dll` |

A ACBrLib não tem suporte a macOS. Nessa plataforma é lançada `PlatformNotSupportedException`.

## Build

Na pasta do projeto:

```bash
dotnet restore
dotnet build            # Debug   -> bin/Debug/net8.0/
dotnet build -c Release # Release -> bin/Release/net8.0/
```

Também é possível compilar pela solução `ACBrLib.NFSeMono.sln`.

A saída contém:
- `ACBrLib.NFSeMono.dll`
- `ACBrLib.NFSeMono.xml`: documentação XML, gerada por `GenerateDocumentationFile`.

O build compila sem erros e sem avisos.
Os métodos de `ACBrLibNFSeMT` herdam a documentação da interface com `<inheritdoc/>`.

## Localização da biblioteca nativa

O nome importado é `ACBrNFSe`.
O `DllImportResolver` registrado em `ACBrLibNFSeBridgeMT` troca esse nome pelo nome da plataforma (tabela acima) e procura a biblioteca nesta ordem:

1. Busca padrão do .NET (`NativeLibrary.TryLoad`). No Linux, isso inclui `LD_LIBRARY_PATH`.
2. Diretório atual (`Environment.CurrentDirectory`).
3. Diretório do assembly.
4. Subpasta `ACBrLib/x64` ou `ACBrLib/x86` dentro do diretório do assembly.
5. No Linux: `/usr/lib`, `/usr/local/lib` e `/lib`. No Windows: a pasta de sistema.

Se a biblioteca não for encontrada, é lançada `DllNotFoundException`.

Exemplo no Linux:

```bash
export LD_LIBRARY_PATH=/caminho/para/acbrlib:$LD_LIBRARY_PATH
```

Outra opção é copiar `libacbrnfse64.so` para `bin/<Configuração>/net8.0/ACBrLib/x64/`.

## Getting Started

`ACBrLibNFSeMT` implementa `IACBrLibNFSe`, a mesma interface da implementação dinâmica (`ACBrNFSe`).
Use sempre a interface: o código da aplicação fica igual para as duas implementações e pode ser testado com um mock da interface.

O construtor **não** inicializa a biblioteca. Chame `Inicializar` antes dos demais métodos.

```csharp
using ACBrLib.Core;
using ACBrLib.NFSe;
using ACBrLib.NFSeMono;

using IACBrLibNFSe nfse = new ACBrLibNFSeMT();

try
{
    // "[Memory]": configuração mantida em memória, sem arquivo INI em disco.
    nfse.Inicializar("[Memory]", "");

    var resposta = EmitirLote(nfse, "nfse.ini", "1");
    Console.WriteLine(resposta);
}
catch (DllNotFoundException ex)
{
    // Biblioteca nativa não encontrada (veja "Localização da biblioteca nativa").
    Console.Error.WriteLine($"ACBrLibNFSe não encontrada: {ex.Message}");
}
catch (ACBrLibTimeoutException ex)
{
    // Tempo de comunicação com o webservice esgotado.
    Console.Error.WriteLine($"Timeout: {ex.Message}");
}
catch (Exception ex)
{
    // Demais erros retornados pela biblioteca (mensagem de NFSE_UltimoRetorno).
    Console.Error.WriteLine($"Erro: {ex.Message}");
}

// Depende só da interface: funciona com ACBrLibNFSeMT (estática) e com ACBrNFSe (dinâmica).
static string EmitirLote(IACBrLibNFSe nfse, string arquivoIni, string lote)
{
    nfse.LimparLista();
    nfse.CarregarINI(arquivoIni);
    return nfse.Emitir(lote, aModoEnvio: 0, aImprimir: false);
}
```

Na implementação dinâmica, o construtor de `ACBrNFSe` ainda chama `Inicializar` por conta própria (até a Fase V). Por isso, ao trocar de implementação, não chame `Inicializar` de novo. Só a criação do objeto muda; o código que usa a interface continua igual.

`IACBrLibNFSe` herda `IDisposable`. `Dispose()` chama `Finalizar()` e libera a instância da biblioteca.

`Nome()` e `Versao()` ainda não fazem parte da interface (entram no `IACBrLibBase` na Fase III da refatoração).
Até lá, use o tipo concreto `ACBrLibNFSeMT` para chamá-los.
