using System.Runtime.InteropServices;
using System.Text;
using System.Reflection;

namespace ACBrLib.IMendesMono;

internal sealed class ACBrLibIMendesBridgeMT
{
    private const string ACBrLibraryName = "ACBrIMendes";

    static ACBrLibIMendesBridgeMT()
    {
        NativeLibrary.SetDllImportResolver(typeof(ACBrLibIMendesBridgeMT).Assembly, DllImportResolver);
    }

    private static IntPtr DllImportResolver(string libraryName, Assembly assembly, DllImportSearchPath? searchPath)
    {
        if (libraryName == ACBrLibraryName)
        {
            string actualLibraryName = GetPlatformSpecificLibraryName();

            // Try to load the library
            if (NativeLibrary.TryLoad(actualLibraryName, assembly, searchPath, out IntPtr handle))
            {
                return handle;
            }

            // If direct load fails, try with common paths
            string[] searchPaths = GetLibrarySearchPaths();
            foreach (string path in searchPaths)
            {
                string fullPath = Path.Combine(path, actualLibraryName);
                if (File.Exists(fullPath) && NativeLibrary.TryLoad(fullPath, out handle))
                {
                    updateEnvPath(path);
                    return handle;
                }
            }

            throw new DllNotFoundException($"Unable to load native library '{actualLibraryName}' for platform.");
        }

        return IntPtr.Zero; // Use default resolver for other libraries
    }

    private static void updateEnvPath(string currentValue)
    {
        var delimiter = RuntimeInformation.IsOSPlatform(OSPlatform.Windows) ? ";" : ":";
        var currentPath = Environment.GetEnvironmentVariable("PATH");
        var updatedPath = string.Concat(currentPath, delimiter, currentValue);
        Environment.SetEnvironmentVariable("PATH", updatedPath);
    }

    private static string GetPlatformSpecificLibraryName()
    {
        string libraryPrefix;
        string extension;
        string arch = Environment.Is64BitProcess ? "64" : "32";

        if (RuntimeInformation.IsOSPlatform(OSPlatform.Windows))
        {
            libraryPrefix = "ACBrIMendes";
            extension = ".dll";
        }
        else if (RuntimeInformation.IsOSPlatform(OSPlatform.Linux))
        {
            libraryPrefix = "libacbrimendes";
            extension = ".so";
        }
        else if (RuntimeInformation.IsOSPlatform(OSPlatform.OSX))
        {
            libraryPrefix = "libacbrimendes";
            extension = ".dylib";
        }
        else
        {
            throw new PlatformNotSupportedException("Unsupported platform for ACBrIMendes library");
        }

        return $"{libraryPrefix}{arch}{extension}";
    }

    private static string[] GetLibrarySearchPaths()
    {
        var paths = new List<string>();

        // Add current directory
        paths.Add(Environment.CurrentDirectory);

        // Add assembly directory
        string? assemblyLocation = Assembly.GetExecutingAssembly().Location;
        if (!string.IsNullOrEmpty(assemblyLocation))
        {
            string? assemblyDir = Path.GetDirectoryName(assemblyLocation);
            if (!string.IsNullOrEmpty(assemblyDir))
            {
                //Add ACBrLib/[Arch] subfolder ...
                var acbrlibPath = Path.Combine(assemblyDir, "ACBrLib", Environment.Is64BitProcess ? "x64" : "x86");
                paths.Add(assemblyDir);
                paths.Add(acbrlibPath);
            }
        }

        // Add platform-specific paths
        if (RuntimeInformation.IsOSPlatform(OSPlatform.Linux))
        {
            paths.AddRange(new[] { "/usr/lib", "/usr/local/lib", "/lib" });
        }
        else if (RuntimeInformation.IsOSPlatform(OSPlatform.Windows))
        {
            paths.Add(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.System)));
        }

        return paths.ToArray();
    }

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_Inicializar(ref IntPtr handle, string eArqConfig, string eChaveCrypt);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_Finalizar(IntPtr handle);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_Nome(IntPtr handle, StringBuilder buffer, ref int bufferSize);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_Versao(IntPtr handle, StringBuilder buffer, ref int bufferSize);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_OpenSSLInfo(IntPtr handle, StringBuilder buffer, ref int bufferSize);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_UltimoRetorno(IntPtr handle, StringBuilder buffer, ref int bufferSize);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_ConfigImportar(IntPtr handle, string eArqConfig);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_ConfigExportar(IntPtr handle, StringBuilder buffer, ref int bufferSize);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_ConfigLer(IntPtr handle, string eArqConfig);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_ConfigGravar(IntPtr handle, string eArqConfig);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_ConfigLerValor(IntPtr handle, string eSessao, string eChave, StringBuilder buffer, ref int bufferSize);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_ConfigGravarValor(IntPtr handle, string eSessao, string eChave, string valor);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_ConsultarDescricao(IntPtr handle, string eDescricao, string eCNPJ, int nTipo, StringBuilder buffer, ref int bufferSize);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_ConsultarAlterados(IntPtr handle, string eUF, string eCNPJ, int nLimite, StringBuilder buffer, ref int bufferSize);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_HistoricoAcesso(IntPtr handle, string eCNPJ, StringBuilder buffer, ref int bufferSize);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_ConsultarRegimesEspeciais(IntPtr handle, string eUF, bool bIncludeTrib, StringBuilder buffer, ref int bufferSize);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_SaneamentoGrades(IntPtr handle, string eArquivoOuIni, StringBuilder buffer, ref int bufferSize);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_Inativar(IntPtr handle, string eArquivoOuIni, StringBuilder buffer, ref int bufferSize);

    [DllImport(ACBrLibraryName, CallingConvention = CallingConvention.Cdecl)]
    public static extern int IMendes_RemoveDevolvidos(IntPtr handle, string eArquivoOuIni, StringBuilder buffer, ref int bufferSize);
}
