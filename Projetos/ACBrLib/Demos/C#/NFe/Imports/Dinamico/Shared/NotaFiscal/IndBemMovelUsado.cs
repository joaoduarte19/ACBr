using System;
using ACBrLib.Core;

namespace ACBrLib.NFe
{
    public enum IndBemMovelUsado
    {
        [EnumValue("")] tieNenhum = 0,

        [EnumValue("1")] ibmuAquisicao = 1,

        [EnumValue("2")] ibmuVenda = 3,

        [EnumValue("3")] ibmuRevenda = 4,

        /// <summary>
        /// Valor anterior. Equivale a ibmuAquisicao ("1").
        /// </summary>
        [Obsolete("Utilize ibmuAquisicao.")]
        tieSim = ibmuAquisicao,

        /// <summary>
        /// Valor anterior. A ACBrLib trata "0" como não informado.
        /// </summary>
        [Obsolete("Utilize tieNenhum.")]
        [EnumValue("0")] tieNao = 2
    }
}
