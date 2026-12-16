using System;

namespace ACBrLib.Core.DFe
{
    /// <summary>
    /// Define qual será a regra aplicada para a geração dos grupos gIBSCBS e gTribSN
    /// </summary>
    public enum GerargIBSCBSegTribSN
    {
        /// <summary>
        /// Nunca gera nenhum dos grupos
        /// </summary>
        [Obsolete("Este valor está obsoleto, utilize fggPelasRegrasNT ou fggSomentegIBSCBS")]        
        fggNunca = 0,

        /// <summary>
        /// Sempre gera os dois grupos
        /// </summary>        
        [Obsolete("Este valor está obsoleto, utilize fggPelasRegrasNT ou fggSomentegIBSCBS")]
        fggSempre = 1,

        /// <summary>
        /// Segue as regras da NT para a geração dos grupos
        /// </summary>
        fggPelasRegrasNT = 2,

        /// <summary>
        /// Gera somente o grupo gIBSCBS
        /// </summary>
        fggSomentegIBSCBS = 3
    }
}