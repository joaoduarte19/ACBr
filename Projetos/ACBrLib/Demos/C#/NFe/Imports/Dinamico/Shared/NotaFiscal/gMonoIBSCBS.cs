namespace ACBrLib.NFe
{
    // Grupos da tributação monofásica do IBS/CBS (CST 620).
    // Cada classe corresponde a uma seção do INI, com o número do item (3 dígitos) como sufixo.

    #region IBS ad rem (por quantidade)

    /// <summary>
    /// Seção [gMonoPadraoIBSQtdeNNN]
    /// </summary>
    public class gMonoPadraoIBSQtde
    {
        public decimal? qBCMono { get; set; }

        public decimal? adRemIBS { get; set; }

        public decimal? vIBSMono { get; set; }
    }

    /// <summary>
    /// Seção [gMonoRetenIBSQtdeNNN]
    /// </summary>
    public class gMonoRetenIBSQtde
    {
        public decimal? qBCMonoReten { get; set; }

        public decimal? adRemIBSReten { get; set; }

        public decimal? vIBSMonoReten { get; set; }
    }

    /// <summary>
    /// Seção [gMonoRetIBSQtdeNNN]
    /// </summary>
    public class gMonoRetIBSQtde
    {
        public decimal? vIBSMonoRet { get; set; }
    }

    /// <summary>
    /// Seção [gpBioDiferencaIBSNNN]
    /// </summary>
    public class gpBioDiferencaIBS
    {
        public decimal? qBCBioComb { get; set; }

        public decimal? vIBSDiferenca { get; set; }
    }

    #endregion IBS ad rem (por quantidade)

    #region IBS ad valorem (por alíquota)

    /// <summary>
    /// Seção [gMonoPadraoIBSAliqNNN]
    /// </summary>
    public class gMonoPadraoIBSAliq
    {
        public decimal? vBCMono { get; set; }

        public decimal? pAliqMonoUF { get; set; }

        public decimal? vIBSMonoUF { get; set; }

        public decimal? pAliqMonoMun { get; set; }

        public decimal? vIBSMonoMun { get; set; }

        public decimal? vIBSMono { get; set; }
    }

    /// <summary>
    /// Seção [gMonoRetenIBSAliqNNN]
    /// </summary>
    public class gMonoRetenIBSAliq
    {
        public decimal? vBCMonoReten { get; set; }

        public decimal? pAliqMonoReten { get; set; }

        public decimal? vIBSMonoReten { get; set; }
    }

    /// <summary>
    /// Seção [gMonoRetIBSAliqNNN]
    /// </summary>
    public class gMonoRetIBSAliq
    {
        public decimal? vIBSMonoRet { get; set; }
    }

    #endregion IBS ad valorem (por alíquota)

    #region CBS ad rem (por quantidade)

    /// <summary>
    /// Seção [gMonoPadraoCBSQtdeNNN]
    /// </summary>
    public class gMonoPadraoCBSQtde
    {
        public decimal? qBCMono { get; set; }

        public decimal? adRemCBS { get; set; }

        public decimal? vCBSMono { get; set; }
    }

    /// <summary>
    /// Seção [gMonoRetenCBSQtdeNNN]
    /// </summary>
    public class gMonoRetenCBSQtde
    {
        public decimal? qBCMonoReten { get; set; }

        public decimal? adRemCBSReten { get; set; }

        public decimal? vCBSMonoReten { get; set; }
    }

    /// <summary>
    /// Seção [gMonoRetCBSQtdeNNN]
    /// </summary>
    public class gMonoRetCBSQtde
    {
        public decimal? vCBSMonoRet { get; set; }
    }

    /// <summary>
    /// Seção [gpBioDiferencaCBSNNN]
    /// </summary>
    public class gpBioDiferencaCBS
    {
        public decimal? qBCBioComb { get; set; }

        public decimal? vCBSDiferenca { get; set; }
    }

    #endregion CBS ad rem (por quantidade)

    #region CBS ad valorem (por alíquota)

    /// <summary>
    /// Seção [gMonoPadraoCBSAliqNNN]
    /// </summary>
    public class gMonoPadraoCBSAliq
    {
        public decimal? vBCMono { get; set; }

        public decimal? pAliqMonoCBS { get; set; }

        public decimal? vCBSMono { get; set; }
    }

    /// <summary>
    /// Seção [gMonoRetenCBSAliqNNN]
    /// </summary>
    public class gMonoRetenCBSAliq
    {
        public decimal? vBCMonoReten { get; set; }

        public decimal? pAliqMonoReten { get; set; }

        public decimal? vCBSMonoReten { get; set; }
    }

    /// <summary>
    /// Seção [gMonoRetCBSAliqNNN]
    /// </summary>
    public class gMonoRetCBSAliq
    {
        public decimal? vCBSMonoRet { get; set; }
    }

    #endregion CBS ad valorem (por alíquota)
}
