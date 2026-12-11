using System.Runtime.InteropServices;
using System.Text;
using System.Reflection;


namespace ACBrLib.NFSeMono;

/// <summary>
/// ACBrLibNFSeBridgeMT é a classe bridge (P/Invoke estático) para os métodos nativos da biblioteca ACBrLibNFSe.
/// </summary>
/// <remarks>
/// Parâmetros de baixo nível comuns às funções nativas:
/// <list type="bullet">
/// <item><description><c>handle</c>: ponteiro da instância da biblioteca (versão MT), obtido em <c>NFSE_Inicializar</c> e passado nas demais chamadas.</description></item>
/// <item><description><c>buffer</c>: <see cref="System.Text.StringBuilder"/> alocado pelo chamador que recebe a resposta da função.</description></item>
/// <item><description><c>bufferSize</c>: na entrada, o tamanho do buffer; na saída, o tamanho real da resposta. Se a resposta for maior que o buffer, ela deve ser obtida com <c>NFSE_UltimoRetorno</c>.</description></item>
/// <item><description>Retorno <see cref="int"/>: código de retorno da função; valores menores que zero indicam erro.</description></item>
/// </list>
/// </remarks>
public class ACBrLibNFSeBridgeMT
{
    private const string ACBrLibraryName = "ACBrNFSe";

    static ACBrLibNFSeBridgeMT()
    {
        NativeLibrary.SetDllImportResolver(typeof(ACBrLibNFSeBridgeMT).Assembly, DllImportResolver);
    }

    private static IntPtr DllImportResolver(string libraryName, Assembly assembly, DllImportSearchPath? searchPath)
    {
        if (libraryName == ACBrLibraryName)
        {
            string actualLibraryName = GetPlatformSpecificLibraryName();

            // Try to load the library
            if (NativeLibrary.TryLoad(actualLibraryName, assembly, searchPath, out IntPtr handle))
            {
                return handle;
            }

            // If direct load fails, try with common paths
            string[] searchPaths = GetLibrarySearchPaths();
            foreach (string path in searchPaths)
            {
                string fullPath = Path.Combine(path, actualLibraryName);
                if (File.Exists(fullPath) && NativeLibrary.TryLoad(fullPath, out handle))
                {
                    return handle;
                }
            }

            throw new DllNotFoundException($"Unable to load native library '{actualLibraryName}' for platform.");
        }

        return IntPtr.Zero; // Use default resolver for other libraries
    }

    private static string GetPlatformSpecificLibraryName()
    {
        string libraryPrefix;
        string extension;
        string arch = Environment.Is64BitProcess ? "64" : "32";

        if (RuntimeInformation.IsOSPlatform(OSPlatform.Windows))
        {
            libraryPrefix = "ACBrNFse";
            extension = ".dll";
        }
        else if (RuntimeInformation.IsOSPlatform(OSPlatform.Linux))
        {
            libraryPrefix = "libacbrnfse";
            extension = ".so";
        }
        else
        {
            throw new PlatformNotSupportedException("Unsupported platform for ACBrNFSe library");
        }

        return $"{libraryPrefix}{arch}{extension}";
    }

    private static string[] GetLibrarySearchPaths()
    {
        var paths = new List<string>();


        // Add current directory
        paths.Add(Environment.CurrentDirectory);


        // Add assembly directory
        string? assemblyLocation = Assembly.GetExecutingAssembly().Location;
        if (!string.IsNullOrEmpty(assemblyLocation))
        {
            string? assemblyDir = Path.GetDirectoryName(assemblyLocation);
            if (!string.IsNullOrEmpty(assemblyDir))
            {
                //Add ACBrLib/[Arch] subfolder ...

                var acbrlibPath = Path.Combine(assemblyDir, "ACBrLib", Environment.Is64BitProcess ? "x64" : "x86");
                paths.Add(assemblyDir);
                paths.Add(acbrlibPath);
            }
        }

        // Add platform-specific paths
        if (RuntimeInformation.IsOSPlatform(OSPlatform.Linux))
        {
            paths.AddRange(new[] { "/usr/lib", "/usr/local/lib", "/lib" });
        }
        else if (RuntimeInformation.IsOSPlatform(OSPlatform.Windows))
        {
            paths.Add(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.System)));
        }

        return paths.ToArray();
    }

    /// <summary>
    /// Método usado para inicializar o componente para uso da biblioteca. Este método necessita sempre ser chamado antes de utilizar qualquer função da biblioteca.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_Inicializar.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_Inicializar(ref IntPtr handle, string eArqConfig, string eChaveCrypt);

    /// <summary>
    /// Método usado para remover o componente ACBrNFSe e suas classes da memória. Este método necessita sempre ser chamado quando não for utilizar mais a biblioteca para não deixar objetos na memória.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_Finalizar.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_Finalizar(IntPtr handle);

    /// <summary>
    /// Método que retorna o nome da biblioteca.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_Nome.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_Nome(IntPtr handle, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método que retorna a versão da biblioteca.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_Versao.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_Versao(IntPtr handle, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método que retorna informações sobre as DLLs de dependência OpenSSL.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_OpenSSLInfo.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_OpenSSLInfo(IntPtr handle, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para retornar o último retorno processado pela biblioteca. Este método necessita ser chamado caso a string seja menor que o retorno ou para retornar a descrição do erro.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_UltimoRetorno.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_UltimoRetorno(IntPtr handle, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para importar a configuração da biblioteca do arquivo INI informado.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConfigImportar.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConfigImportar(IntPtr handle, string eArqConfig);

    /// <summary>
    /// Método usado para exportar a configuração da biblioteca.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConfigExportar.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConfigExportar(IntPtr handle, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para ler a configuração da biblioteca do arquivo INI informado.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConfigLer.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConfigLer(IntPtr handle, string eArqConfig);

    /// <summary>
    /// Método usado para gravar a configuração da biblioteca no arquivo INI informado.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConfigGravar.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConfigGravar(IntPtr handle, string eArqConfig);

    /// <summary>
    /// Método usado para ler um determinado item da configuração.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConfigLerValor.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConfigLerValor(IntPtr handle, string eSessao, string eChave, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para gravar um determinado item da configuração.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConfigGravarValor.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConfigGravarValor(IntPtr handle, string eSessao, string eChave, string valor);

    /// <summary>
    /// Método usado para ler o arquivo XML para o componente ACBrNFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_CarregarXML.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_CarregarXML(IntPtr handle, string eArquivoOuXml);

    /// <summary>
    /// Método usado para ler o arquivo de um XML de Lote, que pode conter até 50 NFSes, para o componente ACBrNFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_CarregarLoteXML.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_CarregarLoteXML(IntPtr handle, string eArquivoOuXml);

    /// <summary>
    /// Método usado para ler o arquivo INI para o componente ACBrNFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_CarregarINI.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_CarregarINI(IntPtr handle, string eArquivoOuIni);

    /// <summary>
    /// Método usado para retornar o XML da NFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ObterXml.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ObterXml(IntPtr handle, int AIndex, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para retornar o XML do RPS.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ObterXmlRps.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ObterXmlRps(IntPtr handle, int AIndex, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para gravar o XML da NFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_GravarXml.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_GravarXml(IntPtr handle, int AIndex, string eNomeArquivo, string ePathArquivo);

    /// <summary>
    /// Método usado para retornar o XML da NFSe em formato INI.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ObterIni.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ObterIni(IntPtr handle, int AIndex, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para gravar o XML da NFSe em formato INI.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_GravarIni.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_GravarIni(IntPtr handle, int AIndex, string eNomeArquivo, string ePathArquivo);

    /// <summary>
    /// Método usado para limpar a lista de notas no componente ACBrNFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_LimparLista.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_LimparLista(IntPtr handle);

    /// <summary>
    /// Método usado para retornar uma lista de dados dos certificados instalados na máquina.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ObterCertificados.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ObterCertificados(IntPtr handle, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para enviar um lote de NFSe para SEFAZ.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_Emitir.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_Emitir(IntPtr handle, string aLote, int aModoEnvio, bool aImprimir, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para cancelar uma NFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_Cancelar.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_Cancelar(IntPtr handle, string aInfCancelamento, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para substituir NFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_SubstituirNFSe.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_SubstituirNFSe(IntPtr handle, string aNumeroNFSe, string aSerieNFSe, string aCodigoCancelamento, string aMotivoCancelamento, string aNumeroLote, string aCodigoVerificacao, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para gerar um link NFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_LinkNFSe.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_LinkNFSe(IntPtr handle, string aNumeroNFSe, string aCodigoVerificacao, string aChaveAcesso, string aValorServico, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para gerar lote NFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_GerarLote.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_GerarLote(IntPtr handle, string aLote, int aQtdMaximaRps, int aModoEnvio, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para gerar token NFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_GerarToken.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_GerarToken(IntPtr handle, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar situação NFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarSituacao.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarSituacao(IntPtr handle, string aProtocolo, string aNumeroLote, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar um lote RPS.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarLoteRps.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarLoteRps(IntPtr handle, string aProcotolo, string aNumLote, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar NFSe por RPS.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarNFSePorRps.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarNFSePorRps(IntPtr handle, string aNumeroRps, string aSerie, string aTipo, string aCodigoVerificacao, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar NFSe por Número.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarNFSePorNumero.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarNFSePorNumero(IntPtr handle, string aNumero, int aPagina, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar NFSe por Período.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarNFSePorPeriodo.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarNFSePorPeriodo(IntPtr handle, DateTime aDataInicial, DateTime aDataFinal, int aPagina, string aNumeroLote, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar NFSe por Faixa.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarNFSePorFaixa.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarNFSePorFaixa(IntPtr handle, string aNumeroInicial, string aNumeroFinal, int aPagina, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar NFSe Genérica.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarNFSeGenerico.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarNFSeGenerico(IntPtr handle, string aInfConsultaNFSe, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para executar uma consulta genérica de link de NFSe, de acordo com o layout exigido pelo provedor.
    /// </summary>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarLinkNFSe(IntPtr handle, string aInfConsultaLinkNFSe, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para enviar e-mail através do componente ACBrNFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_EnviarEmail.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_EnviarEmail(IntPtr handle, string ePara, string eXmlNFSe, bool aEnviaPDF, string eAssunto, string eCc, string eAnexos, string eMensagem);

    /// <summary>
    /// Método usado para imprimir o DANFSe dos NFSes carregados.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_Imprimir.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_Imprimir(IntPtr handle, string cImpressora, int nNumCopias, string bGerarPDF, string bMostrarPreview, string cCancelada);

    /// <summary>
    /// Método usado para gerar o PDF do DANFSe de um NFSe carregado.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ImprimirPDF.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ImprimirPDF(IntPtr handle);

    /// <summary>
    /// Método usado para retornar o PDF do DANFSe em formato Base64.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_SalvarPDF.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_SalvarPDF(IntPtr handle, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar NFSe de serviços prestados por número do documento e período.
    /// </summary>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarNFSeServicoPrestadoPorNumero(IntPtr handle, string aNumero, int aPagina, DateTime aDataInicial, DateTime aDataFinal, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar NFSe de serviços prestados em um determinado período.
    /// </summary>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarNFSeServicoPrestadoPorPeriodo(IntPtr handle, DateTime aDataInicial, DateTime aDataFinal, int aPagina, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar NFSe de serviços prestados por dados do tomador.
    /// </summary>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarNFSeServicoPrestadoPorTomador(IntPtr handle, string aCNPJ, string aInscMun, int aPagina, DateTime aDataInicial, DateTime aDataFinal, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar NFSe de serviços prestados por intermediário do serviço.
    /// </summary>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarNFSeServicoPrestadoPorIntermediario(IntPtr handle, string aCNPJ, string aInscMun, int aPagina, DateTime aDataInicial, DateTime aDataFinal, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar NFSe de serviços tomados por número do documento e período.
    /// </summary>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarNFSeServicoTomadoPorNumero(IntPtr handle, string aNumero, int aPagina, DateTime aDataInicial, DateTime aDataFinal, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar NFSe de serviços tomados por dados do prestador.
    /// </summary>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarNFSeServicoTomadoPorPrestador(IntPtr handle, string aCNPJ, string aInscMun, int aPagina, DateTime aDataInicial, DateTime aDataFinal, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar NFSe de serviços tomados por dados do tomador.
    /// </summary>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarNFSeServicoTomadoPorTomador(IntPtr handle, string aCNPJ, string aInscMun, int aPagina, DateTime aDataInicial, DateTime aDataFinal, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar NFSe de serviços tomados em um determinado período.
    /// </summary>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarNFSeServicoTomadoPorPeriodo(IntPtr handle, DateTime aDataInicial, DateTime aDataFinal, int aPagina, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar NFSe de serviços tomados por intermediário do serviço.
    /// </summary>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarNFSeServicoTomadoPorIntermediario(IntPtr handle, string aCNPJ, string aInscMun, int aPagina, DateTime aDataInicial, DateTime aDataFinal, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para enviar um evento NFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_EnviarEvento.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_EnviarEvento(IntPtr handle, string aInfEvento, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar DPS por Chave.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarDPSPorChave.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarDPSPorChave(IntPtr handle, string aChaveDPS, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar NFSe por Chave.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarNFSePorChave.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarNFSePorChave(IntPtr handle, string aChaveNFSe, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar evento NFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarEvento.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarEvento(IntPtr handle, string aChave, int aTipoEvento, int aNumSeq, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar DFe NFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarDFe.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarDFe(IntPtr handle, int aNSU, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar DFe NFSe por CNPJ/CPF e NSU.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarDFePorCNPJCPFNSU.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarDFePorCNPJCPFNSU(IntPtr handle, string CNPJ, int aNSU, StringBuilder buffer, ref int bufferSize);
    /// <summary>
    /// Método usado para obter DANFSe da NFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ObterDANFSE.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ObterDANFSE(IntPtr handle, string aChaveNFSe, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para consultar parâmetros NFSe.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarParametros.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ConsultarParametros(IntPtr handle, int aTipoParametroMunicipio, string aCodigoServico, DateTime aCompetencia, string aNumeroBeneficio, StringBuilder buffer, ref int bufferSize);

    /// <summary>
    /// Método usado para configurar a versão a ser utilizada.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_SetVersaoDF.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_SetVersaoDF(IntPtr handle, string aVersao);

    /// <summary>
    /// Método usado para obter as informações sobre o provedor configurado.
    /// </summary>
    /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ObterInformacoesProvedor.html"/></remarks>
    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int NFSE_ObterInformacoesProvedor(IntPtr handle, StringBuilder buffer, ref int bufferSize);
}
