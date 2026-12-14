using System.Text;
using ACBrLib.Core;
using ACBrLib.IMendes;

namespace ACBrLib.IMendesMono;

public class ACBrLibIMendesMT : ACBrLibBase, IACBrLibIMendes
{
    private IntPtr libHandle;
    private bool disposed = false;

    public ACBrIMendesConfig Config { get; }

    public ACBrLibIMendesMT(string arquivoConfig = "", string chaveCrypt = "") : base(arquivoConfig, chaveCrypt)
    {
        libHandle = IntPtr.Zero;

        Inicializar(arquivoConfig, chaveCrypt);
        Config = new ACBrIMendesConfig(this);
    }

    public override void Inicializar(string arquivoConfig = "", string chaveCrypt = "")
    {
        int status = ACBrLibIMendesBridgeMT.IMendes_Inicializar(ref libHandle, ToUTF8(arquivoConfig), ToUTF8(chaveCrypt));
        CheckResult(status);
    }

    public override void Finalizar()
    {
        int status = ACBrLibIMendesBridgeMT.IMendes_Finalizar(libHandle);

        if (status == 0) libHandle = IntPtr.Zero;
        CheckResult(status);
    }

    public override string Versao()
    {
        var bufferLen = BUFFER_LEN;
        var buffer = new StringBuilder(bufferLen);
        int status = ACBrLibIMendesBridgeMT.IMendes_Versao(libHandle, buffer, ref bufferLen);
        CheckResult(status);
        return CheckBuffer(buffer, bufferLen);
    }

    public override string Nome()
    {
        var bufferLen = BUFFER_LEN;
        var buffer = new StringBuilder(bufferLen);
        int status = ACBrLibIMendesBridgeMT.IMendes_Nome(libHandle, buffer, ref bufferLen);
        CheckResult(status);
        return CheckBuffer(buffer, bufferLen);
    }

    protected override string GetUltimoRetorno(int iniBufferLen = 0)
    {
        int bufferLen = iniBufferLen < 1 ? BUFFER_LEN : iniBufferLen;
        var buffer = new StringBuilder(bufferLen);
        ACBrLibIMendesBridgeMT.IMendes_UltimoRetorno(libHandle, buffer, ref bufferLen);
        return FromUTF8(buffer);
    }

    public override string OpenSSLInfo()
    {
        var bufferLen = BUFFER_LEN;
        var buffer = new StringBuilder(bufferLen);

        int status = ACBrLibIMendesBridgeMT.IMendes_OpenSSLInfo(libHandle, buffer, ref bufferLen);
        CheckResult(status);
        return CheckBuffer(buffer, bufferLen);
    }

    public void Dispose()
    {
        Dispose(true);
        GC.SuppressFinalize(this);
    }

    protected virtual void Dispose(bool disposing)
    {
        if (!disposed)
        {
            if (disposing)
            {
                Finalizar();
            }
            disposed = true;
        }
    }

    // Métodos de configuração
    public override void ConfigGravar(string eArqConfig = "")
    {
        int status = ACBrLibIMendesBridgeMT.IMendes_ConfigGravar(libHandle, ToUTF8(eArqConfig));
        CheckResult(status);
    }

    public override void ImportarConfig(string eArqConfig)
    {
        int status = ACBrLibIMendesBridgeMT.IMendes_ConfigImportar(libHandle, ToUTF8(eArqConfig));
        CheckResult(status);
    }

    public override string ExportarConfig()
    {
        var bufferLen = BUFFER_LEN;
        var buffer = new StringBuilder(bufferLen);

        int status = ACBrLibIMendesBridgeMT.IMendes_ConfigExportar(libHandle, buffer, ref bufferLen);
        CheckResult(status);
        return CheckBuffer(buffer, bufferLen);
    }

    public override void ConfigLer(string eArqConfig = "")
    {
        int status = ACBrLibIMendesBridgeMT.IMendes_ConfigLer(libHandle, ToUTF8(eArqConfig));
        CheckResult(status);
    }

    public override string ConfigLerValor(string eSessao, string eChave)
    {
        var bufferLen = BUFFER_LEN;
        var buffer = new StringBuilder(bufferLen);

        int status = ACBrLibIMendesBridgeMT.IMendes_ConfigLerValor(libHandle, ToUTF8(eSessao), ToUTF8(eChave), buffer, ref bufferLen);
        CheckResult(status);
        return CheckBuffer(buffer, bufferLen);
    }

    public override void ConfigGravarValor(string eSessao, string eChave, string valor)
    {
        int status = ACBrLibIMendesBridgeMT.IMendes_ConfigGravarValor(libHandle, ToUTF8(eSessao), ToUTF8(eChave), ToUTF8(valor));
        CheckResult(status);
    }

    // Métodos IMendes
    public string ConsultarDescricao(string eDescricao, string eCNPJ = "", int nTipo = 0)
    {
        var bufferLen = BUFFER_LEN;
        var buffer = new StringBuilder(bufferLen);

        var ret = ACBrLibIMendesBridgeMT.IMendes_ConsultarDescricao(libHandle, ToUTF8(eDescricao), ToUTF8(eCNPJ), nTipo, buffer, ref bufferLen);

        CheckResult(ret);

        return CheckBuffer(buffer, bufferLen);
    }

    public string ConsultarAlterados(string eUF, string eCNPJ = "", int nLimite = 0)
    {
        var bufferLen = BUFFER_LEN;
        var buffer = new StringBuilder(bufferLen);

        var ret = ACBrLibIMendesBridgeMT.IMendes_ConsultarAlterados(libHandle, ToUTF8(eUF), ToUTF8(eCNPJ), nLimite, buffer, ref bufferLen);

        CheckResult(ret);

        return CheckBuffer(buffer, bufferLen);
    }

    public string HistoricoAcesso(string eCNPJ = "")
    {
        var bufferLen = BUFFER_LEN;
        var buffer = new StringBuilder(bufferLen);

        var ret = ACBrLibIMendesBridgeMT.IMendes_HistoricoAcesso(libHandle, ToUTF8(eCNPJ), buffer, ref bufferLen);

        CheckResult(ret);

        return CheckBuffer(buffer, bufferLen);
    }

    public string ConsultarRegimesEspeciais(string eUF, bool bIncludeTrib = false)
    {
        var bufferLen = BUFFER_LEN;
        var buffer = new StringBuilder(bufferLen);

        var ret = ACBrLibIMendesBridgeMT.IMendes_ConsultarRegimesEspeciais(libHandle, ToUTF8(eUF), bIncludeTrib, buffer, ref bufferLen);

        CheckResult(ret);

        return CheckBuffer(buffer, bufferLen);
    }

    public string SaneamentoGrades(string eArquivoOuIni)
    {
        var bufferLen = BUFFER_LEN;
        var buffer = new StringBuilder(bufferLen);

        var ret = ACBrLibIMendesBridgeMT.IMendes_SaneamentoGrades(libHandle, ToUTF8(eArquivoOuIni), buffer, ref bufferLen);

        CheckResult(ret);

        return CheckBuffer(buffer, bufferLen);
    }

    public string Inativar(string eArquivoOuIni)
    {
        var bufferLen = BUFFER_LEN;
        var buffer = new StringBuilder(bufferLen);

        var ret = ACBrLibIMendesBridgeMT.IMendes_Inativar(libHandle, ToUTF8(eArquivoOuIni), buffer, ref bufferLen);

        CheckResult(ret);

        return CheckBuffer(buffer, bufferLen);
    }

    public string RemoveDevolvidos(string eArquivoOuIni)
    {
        var bufferLen = BUFFER_LEN;
        var buffer = new StringBuilder(bufferLen);

        var ret = ACBrLibIMendesBridgeMT.IMendes_RemoveDevolvidos(libHandle, ToUTF8(eArquivoOuIni), buffer, ref bufferLen);

        CheckResult(ret);

        return CheckBuffer(buffer, bufferLen);
    }

    public override string ToString()
    {
        return "libHandle: " + libHandle.ToString();
    }
}
