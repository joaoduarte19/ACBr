namespace ACBrLib.NFe
{
    /// <summary>
    /// Grupo de informações do IBS do Simples Nacional (seção [gIBSSNNNN])
    /// </summary>
    public class gIBSSN
    {
        public decimal? pIBSSN { get; set; }

        public decimal? vIBSSN { get; set; }
    }

    /// <summary>
    /// Grupo de informações da CBS do Simples Nacional (seção [gCBSSNNNN])
    /// </summary>
    public class gCBSSN
    {
        public decimal? pCBSSN { get; set; }

        public decimal? vCBSSN { get; set; }
    }

    /// <summary>
    /// Totais do IBS/CBS do Simples Nacional (seção [gTribSNTot])
    /// </summary>
    public class gTribSNTot
    {
        public decimal? vIBSSN { get; set; }

        public decimal? vCBSSN { get; set; }
    }
}
