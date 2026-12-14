using ACBrLib.Core;

namespace ACBrLib.NFe
{
    /// <summary>
    /// Tipo de regime do IBS/CBS do emitente
    /// </summary>
    public enum TipoRegimeIBSCBS
    {
        [EnumValue("")]
        trNenhum,

        [EnumValue("1")]
        trSNRegimeRegular,

        [EnumValue("2")]
        trNormalPendenteCRT1SemRegimeRegular,

        [EnumValue("3")]
        trNormalPendenteCRT2SemRegimeRegular,

        [EnumValue("4")]
        trNormalPendenteCRT12RegimeRegular
    }
}
