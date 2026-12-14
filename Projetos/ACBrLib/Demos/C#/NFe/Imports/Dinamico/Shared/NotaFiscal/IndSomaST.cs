using ACBrLib.Core;

namespace ACBrLib.NFe
{
    /// <summary>
    /// Indica se o valor do PIS ST / COFINS ST compõe o valor total da NF-e
    /// </summary>
    public enum IndSomaST
    {
        [EnumValue("")]
        isNenhum,

        [EnumValue("0")]
        isNaoCompoe,

        [EnumValue("1")]
        isCompoe
    }
}
