using System.Collections.Generic;
using ACBrLib.Core;
using ACBrLib.Core.DFe;

namespace ACBrLib.NFe
{
    /// <summary>
    /// Grupo de Compras Governamentais (seção [gCompraGov])
    /// </summary>
    public class gCompraGovNFe
    {
        #region Properties

        /// <summary>
        /// Tipo de Ente Governamental
        /// </summary>
        public TipoEnteGov tpEnteGov { get; set; }

        /// <summary>
        /// Percentual de redução de alíquota em compra governamental
        /// </summary>
        public decimal pRedutor { get; set; }

        /// <summary>
        /// Tipo Operação Governamental
        /// </summary>
        public TipoOperGov tpOperGov { get; set; }

        /// <summary>
        /// Documentos fiscais referenciados de pagamento anterior (seções [refDFeAntNNN])
        /// </summary>
        [IniIgnore]
        public List<RefDFeAntNFe> refDFeAnt { get; } = new List<RefDFeAntNFe>();

        #endregion Properties
    }

    /// <summary>
    /// Documento fiscal referenciado em compra governamental (seção [refDFeAntNNN])
    /// </summary>
    public class RefDFeAntNFe
    {
        /// <summary>
        /// Chave de acesso do documento fiscal referenciado
        /// </summary>
        public string refDFeAnt { get; set; }
    }
}
