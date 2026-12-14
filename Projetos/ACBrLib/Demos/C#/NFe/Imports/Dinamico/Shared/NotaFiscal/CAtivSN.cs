using ACBrLib.Core;

namespace ACBrLib.NFe
{
    /// <summary>
    /// Código da atividade do Simples Nacional
    /// </summary>
    public enum CAtivSN
    {
        [EnumValue("")]
        caNenhum,

        [EnumValue("01")]
        caRevendaMercadorias,

        [EnumValue("02")]
        caOperacoesSemIncidenciaICMS,

        [EnumValue("03")]
        caVendaMercadorias,

        [EnumValue("04")]
        caOperacoesIndustrializacaoZFM,

        [EnumValue("90")]
        caOperacoesNaoTributaveis
    }
}
