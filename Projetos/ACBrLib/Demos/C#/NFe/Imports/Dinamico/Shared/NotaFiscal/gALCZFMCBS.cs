using ACBrLib.Core;

namespace ACBrLib.NFe
{
    /// <summary>
    /// Grupo de informações da CBS para operações em ALC/ZFM (seção [gALCZFMCBSNNN])
    /// </summary>
    public class gALCZFMCBS
    {
        #region Properties

        /// <summary>
        /// Número do processo SUFRAMA
        /// </summary>
        public string nProcSuframa { get; set; }

        /// <summary>
        /// Alíquota efetiva da CBS no regime regular
        /// </summary>
        public decimal? pAliqEfetRegCBS { get; set; }

        /// <summary>
        /// Tipo da operação em ALC/ZFM
        /// </summary>
        public TipoALCZFMCBS tpALCZFMCBS { get; set; }

        /// <summary>
        /// Valor do tributo da CBS no regime regular
        /// </summary>
        public decimal? vTribRegCBS { get; set; }

        #endregion Properties
    }

    /// <summary>
    /// Tipo da operação em ALC/ZFM
    /// </summary>
    public enum TipoALCZFMCBS
    {
        [EnumValue("")]
        tpALCZFMCBSNenhum,

        [EnumValue("1")]
        tpALCZFMCBSnOpInd,

        [EnumValue("2")]
        tpALCZFMCBSOpInd
    }
}
