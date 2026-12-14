namespace ACBrLib.NFe
{
    /// <summary>
    /// Pagamento vinculado (seção [pgtoVincNN])
    /// </summary>
    public class PgtoVincNFe
    {
        /// <summary>
        /// Número do pagamento
        /// </summary>
        public int nPag { get; set; }

        /// <summary>
        /// Identificador da transação
        /// </summary>
        public string idTransacao { get; set; }

        /// <summary>
        /// Tipo do meio de pagamento
        /// </summary>
        public string tpMeioPgto { get; set; }

        /// <summary>
        /// CNPJ do recebedor
        /// </summary>
        public string CNPJReceb { get; set; }

        /// <summary>
        /// CNPJ base do PSP
        /// </summary>
        public string CNPJBasePSP { get; set; }
    }
}
