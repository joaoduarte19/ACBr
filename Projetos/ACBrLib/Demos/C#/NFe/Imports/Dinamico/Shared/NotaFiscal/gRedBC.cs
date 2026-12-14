namespace ACBrLib.NFe
{
    /// <summary>
    /// Grupo de redução da base de cálculo do IBS/CBS (seção [gRedBCNNN])
    /// </summary>
    public class gRedBC
    {
        /// <summary>
        /// Valor da redução da base de cálculo do IBS
        /// </summary>
        public decimal? vRedBCIBS { get; set; }

        /// <summary>
        /// Valor da redução da base de cálculo da CBS
        /// </summary>
        public decimal? vRedBCCBS { get; set; }
    }
}