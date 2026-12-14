using ACBrLib.Core;

namespace ACBrLib.NFe
{
    /// <summary>
    /// Indicador da operação de contranota de produtor rural (cIndOpCN)
    /// </summary>
    public enum TipoIndOpCN
    {
        [EnumValue("")]
        iocnNenhum,

        [EnumValue("1")]
        iocnContraNotaFixacao,

        [EnumValue("2")]
        iocnContraNotaSimples,

        [EnumValue("3")]
        iocnNFeEntradaComplementacao,

        [EnumValue("4")]
        iocnNFeEntradaSemEmissaoNota,

        [EnumValue("5")]
        iocnNFeEntradaComEmissaoNota
    }
}