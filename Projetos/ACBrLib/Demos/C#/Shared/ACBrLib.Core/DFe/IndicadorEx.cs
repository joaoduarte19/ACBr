namespace ACBrLib.Core.DFe
{
    /// <summary>
    /// Indicador genérico Sim/Não com opção de não informado (TIndicadorEx da ACBr)
    /// </summary>
    public enum IndicadorEx
    {
        [EnumValue("")]
        tieNenhum,

        [EnumValue("1")]
        tieSim,

        [EnumValue("0")]
        tieNao
    }
}