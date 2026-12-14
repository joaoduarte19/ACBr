using System.Collections.Generic;
using ACBrLib.Core;
using ACBrLib.Core.DFe;

namespace ACBrLib.NFe
{
    /// <summary>
    /// Identificação do produto (seção [identProdNNN])
    /// </summary>
    public class IdentProdNFe
    {
        #region Properties

        /// <summary>
        /// Tipo de identificação do produto
        /// </summary>
        public TipoIdentProd tpIdentProd { get; set; }

        /// <summary>
        /// Indicador de veículo automotor
        /// </summary>
        public IndicadorEx indAutomotor { get; set; }

        /// <summary>
        /// Códigos de identificação do produto (seções [cIdentProdNNNJJJ])
        /// </summary>
        public List<CIdentProdNFe> cIdentProd { get; } = new List<CIdentProdNFe>();

        #endregion Properties
    }

    /// <summary>
    /// Código de identificação do produto (seção [cIdentProdNNNJJJ])
    /// </summary>
    public class CIdentProdNFe
    {
        public string cIdentProd { get; set; }
    }

    /// <summary>
    /// Tipo de identificação do produto
    /// </summary>
    public enum TipoIdentProd
    {
        [EnumValue("")]
        tipNenhum,

        [EnumValue("01")]
        tipRENAVAM,

        [EnumValue("02")]
        tipTIE_PRPM,

        [EnumValue("03")]
        tipRAB,

        [EnumValue("04")]
        tipIMEI,

        [EnumValue("05")]
        tipNumSerie,

        [EnumValue("90")]
        tipNumeracao,

        [EnumValue("91")]
        tipOutra,

        [EnumValue("99")]
        tipSemControle
    }
}