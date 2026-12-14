using ACBrLib.Core;

namespace ACBrLib.NFe
{
    /// <summary>
    /// Indicador de referência de perda do DF-e referenciado
    /// </summary>
    public enum IndRefPerda
    {
        [EnumValue("")]
        irpNenhum,

        [EnumValue("1")]
        irpIBSCBS,

        [EnumValue("2")]
        irpICMS,

        [EnumValue("3")]
        irpIBSCBSICMS
    }
}