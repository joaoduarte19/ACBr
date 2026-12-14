namespace ACBrLib.NFe
{
    public class IBSCBSTotNFe
    {
        #region Constructors
        public IBSCBSTotNFe()
        {
            gIBS = new gIBSTot();
            gCBS = new gCBSTot();
            gTribSN = new gTribSNTot();
            gMono = new gIBSCBSMonoTot();
            gEstornoCredTot = new gEstornoCred();
        }
        #endregion Constructors

        #region Properties

        /// <summary>
        /// Valor total da BC do IBS e da CBS
        /// </summary>
        public decimal vBCIBSCBS { get; set; }

        /// <summary>
        /// Grupo total do IBS (seções gIBS, gIBSUFTot e gIBSMunTot)
        /// </summary>
        public gIBSTot gIBS { get; }

        /// <summary>
        /// Grupo total do CBS (seção gCBSTot)
        /// </summary>
        public gCBSTot gCBS { get; }

        /// <summary>
        /// Grupo total do IBS/CBS do Simples Nacional (seção gTribSNTot)
        /// </summary>
        public gTribSNTot gTribSN { get; }

        /// <summary>
        /// Grupo total da tributação monofásica (seção gMono)
        /// </summary>
        public gIBSCBSMonoTot gMono { get; }

        /// <summary>
        /// Grupo total do estorno de crédito (seção gEstornoCredTot)
        /// </summary>
        public gEstornoCred gEstornoCredTot { get; }

        #endregion Properties
    }
}
