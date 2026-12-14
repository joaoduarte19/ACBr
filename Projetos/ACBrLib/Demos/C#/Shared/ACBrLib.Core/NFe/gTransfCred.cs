using ACBrLib.Core.DFe;
using System.Runtime.CompilerServices;

namespace ACBrLib.NFe
{
    /// <summary>
    /// Imposto de Importação
    /// </summary>
    public class gTransfCred
    {
        #region Properties

        /// <summary>
        /// Competência de apuração
        /// </summary>
        public System.DateTime? competApur { get; set; }

        /// <summary>
        /// Valor do IBS
        /// </summary>
        public decimal vIBS { get; set; }

        /// <summary>
        /// Valor do CBS
        /// </summary>
        public decimal vCBS { get; set; }

        #endregion Properties
    }
}