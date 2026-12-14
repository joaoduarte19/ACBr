using System;
using ACBrLib.NFe;

namespace ACBrLib.NFe
{
    public class gEstornoCred
    {      
        #region Properties       

        public decimal vIBSEstCred { get; set; }

        public decimal vCBSEstCred { get; set; }

        /// <summary>
        /// Data da perda (NF-e de débito por perda em estoque)
        /// </summary>
        public DateTime? dPerda { get; set; }

        #endregion
    }
}
