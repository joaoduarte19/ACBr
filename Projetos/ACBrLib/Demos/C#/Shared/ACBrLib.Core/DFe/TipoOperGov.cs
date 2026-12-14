namespace ACBrLib.Core.DFe
{
    public enum TipoOperGov
    {
        [EnumValue("")]
        togNenhum,

        [EnumValue("1")]
        togFornecimento,

        [EnumValue("2")]
        togRecebimentoPag,

        [EnumValue("3")]
        togFornecimentoPagRealizado,

        [EnumValue("4")]
        togRecebimentoPagFornecPosterior,
    }
}
