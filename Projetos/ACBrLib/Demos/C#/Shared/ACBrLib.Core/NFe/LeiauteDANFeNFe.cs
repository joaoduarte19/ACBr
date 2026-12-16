namespace ACBrLib.Core.NFe
{
    /// <summary>
    /// Define o layout de impressão da DANFe
    /// </summary>
    public enum LeiauteDANFeNFe
    {
        /// <summary>
        /// Imprime o DANFe no leiaute antigo sem as informações da RTC
        /// </summary>
        ldPadrao = 0,

        /// <summary>
        /// Imprime o DANFe no novo leiaute com as informações da RTC
        /// </summary>
        ldReformaTributaria = 1      
    }
}