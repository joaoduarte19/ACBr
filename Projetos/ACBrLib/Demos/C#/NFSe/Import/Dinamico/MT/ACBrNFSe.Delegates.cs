using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading.Tasks;
using ACBrLib.Core;

namespace ACBrLib.NFSe
{

    /// <summary>
    /// ACBrNFSeHandle é a classe bridge para os métodos nativos da biblioteca ACBrLibNFSe.
    /// </summary>
    /// <remarks>
    /// Parâmetros de baixo nível comuns aos delegates:
    /// <list type="bullet">
    /// <item><description><c>handle</c>: ponteiro da instância da biblioteca (versão MT), obtido em <c>NFSE_Inicializar</c> e passado nas demais chamadas.</description></item>
    /// <item><description><c>buffer</c>: <see cref="System.Text.StringBuilder"/> alocado pelo chamador que recebe a resposta da função.</description></item>
    /// <item><description><c>bufferSize</c>: na entrada, o tamanho do buffer; na saída, o tamanho real da resposta. Se a resposta for maior que o buffer, ela deve ser obtida com <c>NFSE_UltimoRetorno</c>.</description></item>
    /// <item><description>Retorno <see cref="int"/>: código de retorno da função; valores menores que zero indicam erro.</description></item>
    /// </list>
    /// </remarks>
    public sealed class ACBrNFSeHandle : ACBrLibHandleBase
    {
        
        /// <summary>
        /// Método usado para inicializar o componente para uso da biblioteca. Este método necessita sempre ser chamado antes de utilizar qualquer função da biblioteca.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_Inicializar.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_Inicializar(ref IntPtr handle, string eArqConfig, string eChaveCrypt);

        /// <summary>
        /// Método usado para remover o componente ACBrNFSe e suas classes da memória. Este método necessita sempre ser chamado quando não for utilizar mais a biblioteca para não deixar objetos na memória.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_Finalizar.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_Finalizar(IntPtr handle);

        /// <summary>
        /// Método que retorna o nome da biblioteca.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_Nome.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_Nome(IntPtr handle, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método que retorna a versão da biblioteca.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_Versao.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_Versao(IntPtr handle, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método que retorna informações sobre as DLLs de dependência OpenSSL.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_OpenSSLInfo.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_OpenSSLInfo(IntPtr handle, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para retornar o último retorno processado pela biblioteca. Este método necessita ser chamado caso a string seja menor que o retorno ou para retornar a descrição do erro.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_UltimoRetorno.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_UltimoRetorno(IntPtr handle, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para importar a configuração da biblioteca do arquivo INI informado.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConfigImportar.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConfigImportar(IntPtr handle, string eArqConfig);

        /// <summary>
        /// Método usado para exportar a configuração da biblioteca.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConfigExportar.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConfigExportar(IntPtr handle, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para ler a configuração da biblioteca do arquivo INI informado.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConfigLer.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConfigLer(IntPtr handle, string eArqConfig);

        /// <summary>
        /// Método usado para gravar a configuração da biblioteca no arquivo INI informado.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConfigGravar.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConfigGravar(IntPtr handle, string eArqConfig);

        /// <summary>
        /// Método usado para ler um determinado item da configuração.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConfigLerValor.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConfigLerValor(IntPtr handle, string eSessao, string eChave, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para gravar um determinado item da configuração.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConfigGravarValor.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConfigGravarValor(IntPtr handle, string eSessao, string eChave, string valor);

        /// <summary>
        /// Método usado para ler o arquivo XML para o componente ACBrNFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_CarregarXML.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_CarregarXML(IntPtr handle, string eArquivoOuXml);

        /// <summary>
        /// Método usado para ler o arquivo de um XML de Lote, que pode conter até 50 NFSes, para o componente ACBrNFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_CarregarLoteXML.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_CarregarLoteXML(IntPtr handle, string eArquivoOuXml);

        /// <summary>
        /// Método usado para ler o arquivo INI para o componente ACBrNFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_CarregarINI.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_CarregarINI(IntPtr handle, string eArquivoOuIni);

        /// <summary>
        /// Método usado para retornar o XML da NFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ObterXml.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ObterXml(IntPtr handle, int AIndex, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para retornar o XML do RPS.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ObterXmlRps.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ObterXmlRps(IntPtr handle, int AIndex, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para gravar o XML da NFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_GravarXml.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_GravarXml(IntPtr handle, int AIndex, string eNomeArquivo, string ePathArquivo);

        /// <summary>
        /// Método usado para retornar o XML da NFSe em formato INI.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ObterIni.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ObterIni(IntPtr handle, int AIndex, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para gravar o XML da NFSe em formato INI.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_GravarIni.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_GravarIni(IntPtr handle, int AIndex, string eNomeArquivo, string ePathArquivo);

        /// <summary>
        /// Método usado para limpar a lista de notas no componente ACBrNFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_LimparLista.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_LimparLista(IntPtr handle);

        /// <summary>
        /// Método usado para retornar uma lista de dados dos certificados instalados na máquina.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ObterCertificados.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ObterCertificados(IntPtr handle, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para enviar um lote de NFSe para SEFAZ.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_Emitir.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_Emitir(IntPtr handle, string aLote, int aModoEnvio, bool aImprimir, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para cancelar uma NFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_Cancelar.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_Cancelar(IntPtr handle, string aInfCancelamento, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para substituir NFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_SubstituirNFSe.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_SubstituirNFSe(IntPtr handle, string aNumeroNFSe, string aSerieNFSe, string aCodigoCancelamento, string aMotivoCancelamento, string aNumeroLote, string aCodigoVerificacao, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para gerar um link NFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_LinkNFSe.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_LinkNFSe(IntPtr handle, string aNumeroNFSe, string aCodigoVerificacao, string aChaveAcesso, string aValorServico, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para gerar lote NFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_GerarLote.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_GerarLote(IntPtr handle, string aLote, int aQtdMaximaRps, int aModoEnvio, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para gerar token NFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_GerarToken.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_GerarToken(IntPtr handle, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar situação NFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarSituacao.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarSituacao(IntPtr handle, string aProtocolo, string aNumeroLote, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar um lote RPS.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarLoteRps.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarLoteRps(IntPtr handle, string aProcotolo, string aNumLote, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar NFSe por RPS.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarNFSePorRps.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarNFSePorRps(IntPtr handle, string aNumeroRps, string aSerie, string aTipo, string aCodigoVerificacao, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar NFSe por Número.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarNFSePorNumero.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarNFSePorNumero(IntPtr handle, string aNumero, int aPagina, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar NFSe por Período.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarNFSePorPeriodo.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarNFSePorPeriodo(IntPtr handle, DateTime aDataInicial, DateTime aDataFinal, int aPagina, string aNumeroLote, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar NFSe por Faixa.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarNFSePorFaixa.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarNFSePorFaixa(IntPtr handle, string aNumeroInicial, string aNumeroFinal, int aPagina, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar NFSe Genérica.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarNFSeGenerico.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarNFSeGenerico(IntPtr handle, string aInfConsultaNFSe, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para executar uma consulta genérica de link de NFSe, de acordo com o layout exigido pelo provedor.
        /// </summary>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarLinkNFSe(IntPtr handle, string aInfConsultaLinkNFSe, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para enviar e-mail através do componente ACBrNFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_EnviarEmail.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_EnviarEmail(IntPtr handle, string ePara, string eXmlNFSe, bool aEnviaPDF, string eAssunto, string eCc, string eAnexos, string eMensagem);

        /// <summary>
        /// Método usado para imprimir o DANFSe dos NFSes carregados.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_Imprimir.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_Imprimir(IntPtr handle, string cImpressora, int nNumCopias, string bGerarPDF, string bMostrarPreview, string cCancelada);

        /// <summary>
        /// Método usado para gerar o PDF do DANFSe de um NFSe carregado.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ImprimirPDF.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ImprimirPDF(IntPtr handle);

        /// <summary>
        /// Método usado para retornar o PDF do DANFSe em formato Base64.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_SalvarPDF.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_SalvarPDF(IntPtr handle, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar NFSe de serviços prestados por número do documento e período.
        /// </summary>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarNFSeServicoPrestadoPorNumero(IntPtr handle, string aNumero, int aPagina, DateTime aDataInicial, DateTime aDataFinal, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar NFSe de serviços prestados em um determinado período.
        /// </summary>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarNFSeServicoPrestadoPorPeriodo(IntPtr handle, DateTime aDataInicial, DateTime aDataFinal, int aPagina, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar NFSe de serviços prestados por dados do tomador.
        /// </summary>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarNFSeServicoPrestadoPorTomador(IntPtr handle, string aCNPJ, string aInscMun, int aPagina, DateTime aDataInicial, DateTime aDataFinal, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar NFSe de serviços prestados por intermediário do serviço.
        /// </summary>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarNFSeServicoPrestadoPorIntermediario(IntPtr handle, string aCNPJ, string aInscMun, int aPagina, DateTime aDataInicial, DateTime aDataFinal, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar NFSe de serviços tomados por número do documento e período.
        /// </summary>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarNFSeServicoTomadoPorNumero(IntPtr handle, string aNumero, int aPagina, DateTime aDataInicial, DateTime aDataFinal, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar NFSe de serviços tomados por dados do prestador.
        /// </summary>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarNFSeServicoTomadoPorPrestador(IntPtr handle, string aCNPJ, string aInscMun, int aPagina, DateTime aDataInicial, DateTime aDataFinal, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar NFSe de serviços tomados por dados do tomador.
        /// </summary>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarNFSeServicoTomadoPorTomador(IntPtr handle, string aCNPJ, string aInscMun, int aPagina, DateTime aDataInicial, DateTime aDataFinal, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar NFSe de serviços tomados em um determinado período.
        /// </summary>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarNFSeServicoTomadoPorPeriodo(IntPtr handle, DateTime aDataInicial, DateTime aDataFinal, int aPagina, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar NFSe de serviços tomados por intermediário do serviço.
        /// </summary>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarNFSeServicoTomadoPorIntermediario(IntPtr handle, string aCNPJ, string aInscMun, int aPagina, DateTime aDataInicial, DateTime aDataFinal, int aTipoPeriodo, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para enviar um evento NFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_EnviarEvento.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_EnviarEvento(IntPtr handle, string aInfEvento, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar DPS por Chave.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarDPSPorChave.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarDPSPorChave(IntPtr handle, string aChaveDPS, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar NFSe por Chave.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarNFSePorChave.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarNFSePorChave(IntPtr handle, string aChaveNFSe, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar evento NFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarEvento.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarEvento(IntPtr handle, string aChave, int aTipoEvento, int aNumSeq, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar DFe NFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarDFe.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarDFe(IntPtr handle, int aNSU, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar DFe NFSe por CNPJ/CPF e NSU.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarDFePorCNPJCPFNSU.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarDFePorCNPJCPFNSU(IntPtr handle, string CNPJ, int aNSU, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para obter DANFSe da NFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ObterDANFSE.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ObterDANFSE(IntPtr handle, string aChaveNFSe, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para consultar parâmetros NFSe.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ConsultarParametros.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ConsultarParametros(IntPtr handle, int aTipoParametroMunicipio, string aCodigoServico, DateTime aCompetencia, string aNumeroBeneficio, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para obter as informações sobre o provedor configurado.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_ObterInformacoesProvedor.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_ObterInformacoesProvedor(IntPtr handle, StringBuilder buffer, ref int bufferSize);

        /// <summary>
        /// Método usado para configurar a versão a ser utilizada.
        /// </summary>
        /// <remarks>Documentação: <see href="https://acbr.sourceforge.io/ACBrLib/NFSE_SetVersaoDF.html"/></remarks>
        [UnmanagedFunctionPointer(CallingConvention.Cdecl)]
        public delegate int NFSE_SetVersaoDF(IntPtr handle, string aVersao);
        /// <summary>
        /// Inicializa os métodos nativos da biblioteca ACBrLibNFSe, mapeando cada método nativo para um delegate correspondente. Essa configuração é essencial para que o ACBrNFSe possa chamar os métodos nativos de forma segura e eficiente, garantindo a correta comunicação entre o código gerenciado em C# e a biblioteca nativa.
        /// </summary>
        protected override void InitializeMethods()
        {
            AddMethod<NFSE_Inicializar>("NFSE_Inicializar");
            AddMethod<NFSE_Finalizar>("NFSE_Finalizar");
            AddMethod<NFSE_Nome>("NFSE_Nome");
            AddMethod<NFSE_Versao>("NFSE_Versao");
            AddMethod<NFSE_OpenSSLInfo>("NFSE_OpenSSLInfo");
            AddMethod<NFSE_UltimoRetorno>("NFSE_UltimoRetorno");
            AddMethod<NFSE_ConfigImportar>("NFSE_ConfigImportar");
            AddMethod<NFSE_ConfigExportar>("NFSE_ConfigExportar");
            AddMethod<NFSE_ConfigLer>("NFSE_ConfigLer");
            AddMethod<NFSE_ConfigGravar>("NFSE_ConfigGravar");
            AddMethod<NFSE_ConfigLerValor>("NFSE_ConfigLerValor");
            AddMethod<NFSE_ConfigGravarValor>("NFSE_ConfigGravarValor");
            AddMethod<NFSE_CarregarXML>("NFSE_CarregarXML");
            AddMethod<NFSE_CarregarLoteXML>("NFSE_CarregarLoteXML");
            AddMethod<NFSE_CarregarINI>("NFSE_CarregarINI");
            AddMethod<NFSE_ObterXml>("NFSE_ObterXml");
            AddMethod<NFSE_ObterXmlRps>("NFSE_ObterXmlRps");
            AddMethod<NFSE_GravarXml>("NFSE_GravarXml");
            AddMethod<NFSE_ObterIni>("NFSE_ObterIni");
            AddMethod<NFSE_GravarIni>("NFSE_GravarIni");
            AddMethod<NFSE_LimparLista>("NFSE_LimparLista");
            AddMethod<NFSE_ObterCertificados>("NFSE_ObterCertificados");
            AddMethod<NFSE_Emitir>("NFSE_Emitir");
            AddMethod<NFSE_Cancelar>("NFSE_Cancelar");
            AddMethod<NFSE_SubstituirNFSe>("NFSE_SubstituirNFSe");
            AddMethod<NFSE_LinkNFSe>("NFSE_LinkNFSe");
            AddMethod<NFSE_GerarLote>("NFSE_GerarLote");
            AddMethod<NFSE_GerarToken>("NFSE_GerarToken");
            AddMethod<NFSE_ConsultarSituacao>("NFSE_ConsultarSituacao");
            AddMethod<NFSE_ConsultarLoteRps>("NFSE_ConsultarLoteRps");
            AddMethod<NFSE_ConsultarNFSePorRps>("NFSE_ConsultarNFSePorRps");
            AddMethod<NFSE_ConsultarNFSePorNumero>("NFSE_ConsultarNFSePorNumero");
            AddMethod<NFSE_ConsultarNFSePorPeriodo>("NFSE_ConsultarNFSePorPeriodo");
            AddMethod<NFSE_ConsultarNFSePorFaixa>("NFSE_ConsultarNFSePorFaixa");
            AddMethod<NFSE_ConsultarNFSeGenerico>("NFSE_ConsultarNFSeGenerico");
            AddMethod<NFSE_ConsultarLinkNFSe>("NFSE_ConsultarLinkNFSe");
            AddMethod<NFSE_EnviarEmail>("NFSE_EnviarEmail");
            AddMethod<NFSE_Imprimir>("NFSE_Imprimir");
            AddMethod<NFSE_ImprimirPDF>("NFSE_ImprimirPDF");
            AddMethod<NFSE_SalvarPDF>("NFSE_SalvarPDF");
            AddMethod<NFSE_ConsultarNFSeServicoPrestadoPorNumero>("NFSE_ConsultarNFSeServicoPrestadoPorNumero");
            AddMethod<NFSE_ConsultarNFSeServicoPrestadoPorPeriodo>("NFSE_ConsultarNFSeServicoPrestadoPorPeriodo");
            AddMethod<NFSE_ConsultarNFSeServicoPrestadoPorTomador>("NFSE_ConsultarNFSeServicoPrestadoPorTomador");
            AddMethod<NFSE_ConsultarNFSeServicoPrestadoPorIntermediario>("NFSE_ConsultarNFSeServicoPrestadoPorIntermediario");
            AddMethod<NFSE_ConsultarNFSeServicoTomadoPorNumero>("NFSE_ConsultarNFSeServicoTomadoPorNumero");
            AddMethod<NFSE_ConsultarNFSeServicoTomadoPorPrestador>("NFSE_ConsultarNFSeServicoTomadoPorPrestador");
            AddMethod<NFSE_ConsultarNFSeServicoTomadoPorTomador>("NFSE_ConsultarNFSeServicoTomadoPorTomador");
            AddMethod<NFSE_ConsultarNFSeServicoTomadoPorPeriodo>("NFSE_ConsultarNFSeServicoTomadoPorPeriodo");
            AddMethod<NFSE_ConsultarNFSeServicoTomadoPorIntermediario>("NFSE_ConsultarNFSeServicoTomadoPorIntermediario");
            AddMethod<NFSE_EnviarEvento>("NFSE_EnviarEvento");
            AddMethod<NFSE_ConsultarDPSPorChave>("NFSE_ConsultarDPSPorChave");
            AddMethod<NFSE_ConsultarNFSePorChave>("NFSE_ConsultarNFSePorChave");
            AddMethod<NFSE_ConsultarEvento>("NFSE_ConsultarEvento");
            AddMethod<NFSE_ConsultarDFe>("NFSE_ConsultarDFe");
            AddMethod<NFSE_ConsultarDFePorCNPJCPFNSU>("NFSE_ConsultarDFePorCNPJCPFNSU");
            AddMethod<NFSE_ObterDANFSE>("NFSE_ObterDANFSE");
            AddMethod<NFSE_ConsultarParametros>("NFSE_ConsultarParametros");
            AddMethod<NFSE_ObterInformacoesProvedor>("NFSE_ObterInformacoesProvedor");
            AddMethod<NFSE_SetVersaoDF>("NFSE_SetVersaoDF");
        }

        /// <inheritdoc />
        protected override string GetLibraryName()
        {
            var arch = Environment.Is64BitProcess ? "64" : "32";
            if (PlatformID.Unix == Environment.OSVersion.Platform)
                return $"libacbrnfse{arch}.so";

            return $"ACBrNFSe{arch}.dll";
        }

        private static readonly Lazy<ACBrNFSeHandle> instance = new Lazy<ACBrNFSeHandle>(() => new ACBrNFSeHandle());
        /// <summary>
        /// Retorna a instância singleton do ACBrNFSeHandle, garantindo que apenas uma instância seja criada durante a execução do programa. Essa abordagem é eficiente e segura para o gerenciamento dos recursos da biblioteca ACBrLibNFSe, evitando problemas de concorrência e garantindo que os métodos nativos sejam acessados de forma consistente.
        /// </summary>
        public static ACBrNFSeHandle Instance => instance.Value;

    }
}