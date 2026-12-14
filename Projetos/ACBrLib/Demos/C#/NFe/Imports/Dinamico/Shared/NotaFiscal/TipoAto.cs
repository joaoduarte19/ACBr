using ACBrLib.Core;

namespace ACBrLib.NFe
{
    /// <summary>
    /// Tipo do ato concessório do processo referenciado
    /// </summary>
    public enum TipoAto
    {
        [EnumValue("")]
        taNenhum,

        [EnumValue("08")]
        taTermoAcordo,

        [EnumValue("10")]
        taRegimeEspecial,

        [EnumValue("12")]
        taAutorizacaoEspecifica,

        [EnumValue("14")]
        taAjusteSNIEF,

        [EnumValue("15")]
        taConvenioICMS
    }
}
