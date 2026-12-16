// =============================================================================
//  Morrowveil Voix : appli Windows tout-en-un (.NET Framework 4, C# 5)
//
//  - installe sa propre copie de Mumble (client officiel, téléchargé une seule fois depuis
//    GitHub et vérifié par son empreinte SHA-256), sans droits administrateur et sans
//    toucher à un Mumble déjà installé sur le PC ;
//  - lui donne son propre profil : son 3D, plugin « Link », identité (certificat) créée ici,
//    pas d'assistant au premier lancement, rangé près de l'horloge ;
//  - lit la clé mvvoix://hôte:port/CODE (presse-papiers, SavedVariables de l'addon, saisie)
//    et se connecte à la passerelle du serveur ;
//  - lance Mumble connecté sous le nom du personnage, le relance si on change de personnage,
//    le ferme quand on quitte l'appli ;
//  - écrit la position et l'orientation du personnage dans la mémoire partagée « MumbleLink »
//    (20 fois par seconde, interpolées) : Mumble fait le son 3D tout seul (mode casque : gauche et
//    droite nettes ; la voix baisse avec la distance jusqu'au silence là où le serveur sépare les salons).
//    Vérifié avec le vrai Mumble : chaque paquet de voix part avec la position convertie.
//
//  Compilation : compiler.bat (utilise le compilateur C# fourni avec Windows).
// =============================================================================
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Diagnostics;
using System.Drawing;
using System.Globalization;
using System.IO;
using System.IO.MemoryMappedFiles;
using System.Linq;
using System.Net;
using System.Net.Sockets;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Web.Script.Serialization;
using System.Windows.Forms;
using Microsoft.Win32;

[assembly: AssemblyTitle("Morrowveil Voix")]
[assembly: AssemblyDescription("Voix de proximité du serveur Morrowveil : Mumble intégré et son 3D")]
[assembly: AssemblyProduct("Morrowveil")]
[assembly: AssemblyVersion("2.0.2.0")]
[assembly: AssemblyFileVersion("2.0.2.0")]

namespace MorrowveilVoix
{
    static class Program
    {
        public const string VERSION = "2.0.2";

        [STAThread]
        static int Main(string[] args)
        {
#if TESTS
            return Tests.Lancer(args);
#else
            bool nouveau;
            using (var verrou = new Mutex(true, "Local\\MorrowveilVoix", out nouveau))
            {
                if (!nouveau)
                {
                    MessageBox.Show("Morrowveil Voix est déjà lancé : son icône est près de l'horloge.", "Morrowveil Voix");
                    return 0;
                }
                Application.EnableVisualStyles();
                Application.SetCompatibleTextRenderingDefault(false);
                Application.Run(new Appli(args));
            }
            return 0;
#endif
        }
    }

    // -------------------------------------------------------------------------
    //  Clé de connexion : mvvoix://hôte:port/ABCD-EFGH
    // -------------------------------------------------------------------------
    sealed class Cle
    {
        public string Hote;
        public int Port;
        public string Code;

        static readonly Regex Motif = new Regex(@"mvvoix://([A-Za-z0-9.\-]+):(\d{1,5})/([A-Za-z0-9]{4}-[A-Za-z0-9]{4})",
            RegexOptions.IgnoreCase | RegexOptions.CultureInvariant);

        public static Cle Lire(string texte)
        {
            if (string.IsNullOrEmpty(texte)) return null;
            var m = Motif.Match(texte);
            if (!m.Success) return null;
            int port;
            if (!int.TryParse(m.Groups[2].Value, out port) || port < 1 || port > 65535) return null;
            return new Cle { Hote = m.Groups[1].Value, Port = port, Code = m.Groups[3].Value.ToUpperInvariant() };
        }

        public override string ToString()
        {
            return string.Format("mvvoix://{0}:{1}/{2}", Hote, Port, Code);
        }
    }

    // -------------------------------------------------------------------------
    //  Réglages de l'appli : %APPDATA%\MorrowveilVoix\config.txt
    //  (clé du serveur, connexion auto, identité Mumble : garde ce fichier pour toi)
    // -------------------------------------------------------------------------
    static class Reglages
    {
        static string Dossier
        {
            get
            {
                return MumbleIntegre.Racine != null ? Path.Combine(MumbleIntegre.Racine, "appdata")   // tests
                    : Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "MorrowveilVoix");
            }
        }

        public static Dictionary<string, string> Lire()
        {
            var d = new Dictionary<string, string>();
            try
            {
                foreach (var l in File.ReadAllLines(Path.Combine(Dossier, "config.txt"), Encoding.UTF8))
                {
                    int i = l.IndexOf('=');
                    if (i > 0) d[l.Substring(0, i).Trim()] = l.Substring(i + 1).Trim();
                }
            }
            catch (IOException) { }
            catch (UnauthorizedAccessException) { }
            return d;
        }

        public static void Ecrire(Dictionary<string, string> d)
        {
            try
            {
                Directory.CreateDirectory(Dossier);
                File.WriteAllLines(Path.Combine(Dossier, "config.txt"), d.Select(kv => kv.Key + "=" + kv.Value).ToArray(),
                    new UTF8Encoding(false));
            }
            catch (IOException) { }
            catch (UnauthorizedAccessException) { }
        }
    }

    // -------------------------------------------------------------------------
    //  Recherche de la clé : presse-papiers, puis SavedVariables de l'addon
    // -------------------------------------------------------------------------
    static class Recherche
    {
        [DllImport("kernel32.dll", SetLastError = true)]
        static extern IntPtr OpenProcess(int acces, bool heriter, int pid);

        [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
        static extern bool QueryFullProcessImageName(IntPtr h, int flags, StringBuilder nom, ref int taille);

        [DllImport("kernel32.dll")]
        static extern bool CloseHandle(IntPtr h);

        public static Cle PressePapiers()
        {
            try
            {
                if (Clipboard.ContainsText()) return Cle.Lire(Clipboard.GetText());
            }
            catch (ExternalException) { }
            catch (ThreadStateException) { }
            return null;
        }

        public static string CheminProcessus(Process p)
        {
            IntPtr h = OpenProcess(0x1000, false, p.Id);   // PROCESS_QUERY_LIMITED_INFORMATION
            if (h == IntPtr.Zero) return null;
            try
            {
                var sb = new StringBuilder(1024);
                int taille = sb.Capacity;
                return QueryFullProcessImageName(h, 0, sb, ref taille) ? sb.ToString(0, taille) : null;
            }
            finally { CloseHandle(h); }
        }

        public static List<string> DossiersWow()
        {
            var dossiers = new List<string>();
            foreach (var p in Process.GetProcesses())
            {
                try
                {
                    string nom = p.ProcessName.ToLowerInvariant();
                    if (nom != "wow" && !nom.StartsWith("wow_") && !nom.StartsWith("wow-") && p.MainWindowTitle != "World of Warcraft")
                        continue;
                    string exe = CheminProcessus(p);
                    if (exe != null) dossiers.Add(Path.GetDirectoryName(exe));
                }
                catch (InvalidOperationException) { }
                catch (Win32Exception) { }
                finally { p.Dispose(); }
            }
            foreach (var cle in new[] { @"SOFTWARE\WOW6432Node\Blizzard Entertainment\World of Warcraft",
                                        @"SOFTWARE\Blizzard Entertainment\World of Warcraft" })
            {
                try
                {
                    using (var k = Registry.LocalMachine.OpenSubKey(cle))
                    {
                        var v = k == null ? null : k.GetValue("InstallPath") as string;
                        if (!string.IsNullOrEmpty(v)) dossiers.Add(v);
                    }
                }
                catch (System.Security.SecurityException) { }
            }
            return dossiers.Distinct(StringComparer.OrdinalIgnoreCase).Where(Directory.Exists).ToList();
        }

        public static Cle SavedVariables()
        {
            FileInfo recent = null;
            foreach (var dossier in DossiersWow())
            {
                string comptes = Path.Combine(dossier, "WTF", "Account");
                if (!Directory.Exists(comptes)) continue;
                try
                {
                    foreach (var f in Directory.GetFiles(comptes, "MorrowveilVoix.lua", SearchOption.AllDirectories))
                    {
                        var fi = new FileInfo(f);
                        if (recent == null || fi.LastWriteTimeUtc > recent.LastWriteTimeUtc) recent = fi;
                    }
                }
                catch (IOException) { }
                catch (UnauthorizedAccessException) { }
            }
            if (recent == null) return null;
            try { return Cle.Lire(File.ReadAllText(recent.FullName)); }
            catch (IOException) { return null; }
        }
    }

    // -------------------------------------------------------------------------
    //  Mémoire partagée MumbleLink (structure LinkedMem du plugin « Link » de Mumble)
    // -------------------------------------------------------------------------
    sealed class Lien : IDisposable
    {
        public const int TAILLE = 5460;
        const int O_VERSION = 0, O_TICK = 4, O_AV_POS = 8, O_AV_FRONT = 20, O_AV_TOP = 32, O_NOM = 44;
        const int O_CAM_POS = 556, O_CAM_FRONT = 568, O_CAM_TOP = 580, O_IDENTITE = 592;
        const int O_CTX_LEN = 1104, O_CTX = 1108, O_DESC = 1364;
        public const float YARD = 0.9144f;

        MemoryMappedFile mmf;
        MemoryMappedViewAccessor vue;
        uint tick;
        bool actif;
        string identiteEcrite, contexteEcrit;

        public bool Actif { get { return actif; } }

        public void Ouvrir()
        {
            if (vue != null) return;
            mmf = MemoryMappedFile.CreateOrOpen("MumbleLink", TAILLE, MemoryMappedFileAccess.ReadWrite);
            vue = mmf.CreateViewAccessor(0, TAILLE, MemoryMappedFileAccess.ReadWrite);
        }

        // Repère de WoW (x nord, y ouest, z haut, yards) -> repère de Mumble (main gauche : X droite/est,
        // Y haut, Z avant/nord, mètres). Orientation WoW : 0 = nord, sens trigonométrique.
        public static float[] Position(float x, float y, float z)
        {
            return new[] { -y * YARD, z * YARD, x * YARD };
        }

        // Angle interpolé de a vers b (fraction t), par le plus court chemin (de 6,2 à 0,1 : on passe par 2π)
        public static float Angle(float a, float b, float t)
        {
            double d = b - a;
            while (d > Math.PI) d -= 2 * Math.PI;
            while (d < -Math.PI) d += 2 * Math.PI;
            return (float)(a + d * t);
        }

        public static float[] Direction(float o)
        {
            return new[] { (float)-Math.Sin(o), 0f, (float)Math.Cos(o) };
        }

        void Vecteur(int offset, float[] v)
        {
            vue.Write(offset, v[0]);
            vue.Write(offset + 4, v[1]);
            vue.Write(offset + 8, v[2]);
        }

        void Chaine(int offset, string s, int max)
        {
            var octets = new byte[max * 2];
            var e = Encoding.Unicode.GetBytes(s ?? "");
            Array.Copy(e, octets, Math.Min(e.Length, octets.Length - 2));
            vue.WriteArray(offset, octets, 0, octets.Length);
        }

        public void Ecrire(float[] pos, float[] avant, string identite, string contexte)
        {
            Ouvrir();
            var haut = new[] { 0f, 1f, 0f };
            if (!actif || identite != identiteEcrite || contexte != contexteEcrit)
            {
                Chaine(O_NOM, "Morrowveil", 256);
                Chaine(O_IDENTITE, identite, 256);
                var ctx = new byte[256];
                var c = Encoding.UTF8.GetBytes(contexte ?? "");
                int n = Math.Min(c.Length, 256);
                Array.Copy(c, ctx, n);
                vue.Write(O_CTX_LEN, (uint)n);
                vue.WriteArray(O_CTX, ctx, 0, ctx.Length);
                Chaine(O_DESC, "Morrowveil : voix de proximité (World of Warcraft 3.3.5a)", 2048);
                identiteEcrite = identite;
                contexteEcrit = contexte;
            }
            Vecteur(O_AV_POS, pos);
            Vecteur(O_AV_FRONT, avant);
            Vecteur(O_AV_TOP, haut);
            Vecteur(O_CAM_POS, pos);
            Vecteur(O_CAM_FRONT, avant);
            Vecteur(O_CAM_TOP, haut);
            vue.Write(O_VERSION, (uint)2);
            vue.Write(O_TICK, ++tick);
            actif = true;
        }

        public void Couper()
        {
            if (vue != null && actif) vue.Write(O_VERSION, (uint)0);
            actif = false;
            identiteEcrite = contexteEcrit = null;
        }

        public void Dispose()
        {
            Couper();
            if (vue != null) vue.Dispose();
            if (mmf != null) mmf.Dispose();
            vue = null;
            mmf = null;
        }
    }

    // -------------------------------------------------------------------------
    //  Encodage DER (ASN.1) minimal : certificat X.509 et PKCS#12
    // -------------------------------------------------------------------------
    static class Der
    {
        public static byte[] Tlv(int tag, params byte[][] parties)
        {
            int n = parties.Sum(p => p.Length);
            var ms = new MemoryStream();
            ms.WriteByte((byte)tag);
            if (n < 0x80) ms.WriteByte((byte)n);
            else
            {
                var l = new List<byte>();
                for (int v = n; v > 0; v >>= 8) l.Insert(0, (byte)(v & 0xff));
                ms.WriteByte((byte)(0x80 | l.Count));
                ms.Write(l.ToArray(), 0, l.Count);
            }
            foreach (var p in parties) ms.Write(p, 0, p.Length);
            return ms.ToArray();
        }

        public static byte[] Seq(params byte[][] p) { return Tlv(0x30, p); }
        public static byte[] Set(params byte[][] p) { return Tlv(0x31, p); }
        public static byte[] Ctx(int n, params byte[][] p) { return Tlv(0xA0 + n, p); }
        public static byte[] Nul() { return new byte[] { 0x05, 0x00 }; }
        public static byte[] Octets(byte[] b) { return Tlv(0x04, b); }
        public static byte[] Bits(byte[] b) { return Tlv(0x03, new byte[] { 0 }, b); }
        public static byte[] Utf8(string s) { return Tlv(0x0C, Encoding.UTF8.GetBytes(s)); }
        public static byte[] Bmp(string s) { return Tlv(0x1E, Encoding.BigEndianUnicode.GetBytes(s)); }

        // Entier positif (octets grand-boutistes, comme RSAParameters)
        public static byte[] Entier(byte[] v)
        {
            int i = 0;
            while (i < v.Length - 1 && v[i] == 0) i++;
            var r = v.Skip(i).ToList();
            if ((r[0] & 0x80) != 0) r.Insert(0, 0);
            return Tlv(0x02, r.ToArray());
        }

        public static byte[] Entier(long n)
        {
            var b = BitConverter.GetBytes(n);
            if (BitConverter.IsLittleEndian) Array.Reverse(b);
            return Entier(b);
        }

        public static byte[] Oid(string oid)
        {
            var p = oid.Split('.').Select(s => ulong.Parse(s, CultureInfo.InvariantCulture)).ToArray();
            var o = new List<byte> { (byte)(p[0] * 40 + p[1]) };
            for (int i = 2; i < p.Length; i++)
            {
                var g = new List<byte>();
                ulong v = p[i];
                g.Insert(0, (byte)(v & 0x7f));
                for (v >>= 7; v > 0; v >>= 7) g.Insert(0, (byte)(0x80 | (v & 0x7f)));
                o.AddRange(g);
            }
            return Tlv(0x06, o.ToArray());
        }

        public static byte[] Date(DateTime t)
        {
            t = t.ToUniversalTime();
            return t.Year < 2050
                ? Tlv(0x17, Encoding.ASCII.GetBytes(t.ToString("yyMMddHHmmss", CultureInfo.InvariantCulture) + "Z"))
                : Tlv(0x18, Encoding.ASCII.GetBytes(t.ToString("yyyyMMddHHmmss", CultureInfo.InvariantCulture) + "Z"));
        }
    }

    // -------------------------------------------------------------------------
    //  Identité Mumble : certificat client auto-signé + clé RSA 2048, au format que Mumble
    //  range dans ses réglages (PKCS#12 sans mot de passe, en base64). Le serveur Morrowveil
    //  lie ton compte à cette identité : elle est créée une fois puis gardée dans config.txt.
    // -------------------------------------------------------------------------
    static class Identite
    {
        const string RSA_CHIFFREMENT = "1.2.840.113549.1.1.1", SHA256_RSA = "1.2.840.113549.1.1.11", NOM_COMMUN = "2.5.4.3";
        const string DONNEES = "1.2.840.113549.1.7.1", SAC_CLE = "1.2.840.113549.1.12.10.1.1", SAC_CERT = "1.2.840.113549.1.12.10.1.3";
        const string CERT_X509 = "1.2.840.113549.1.9.22.1", ID_CLE_LOCALE = "1.2.840.113549.1.9.21", NOM_AFFICHE = "1.2.840.113549.1.9.20";
        const string SHA1_OID = "1.3.14.3.2.26";
        const int ITERATIONS = 2048;

        public static string Nouvelle(string nom)
        {
            // fournisseur 24 = PROV_RSA_AES (signature SHA-256) ; clé éphémère, exportée ici
            using (var rsa = new RSACryptoServiceProvider(2048, new CspParameters(24)))
            {
                rsa.PersistKeyInCsp = false;
                var k = rsa.ExportParameters(true);
                return Convert.ToBase64String(Pkcs12(Certificat(rsa, k, nom), ClePrivee(k)));
            }
        }

        static byte[] AlgoRsa() { return Der.Seq(Der.Oid(RSA_CHIFFREMENT), Der.Nul()); }

        static byte[] Aleatoire(int n)
        {
            var b = new byte[n];
            using (var g = RandomNumberGenerator.Create()) g.GetBytes(b);
            return b;
        }

        public static byte[] Certificat(RSACryptoServiceProvider rsa, RSAParameters k, string nom)
        {
            var serie = Aleatoire(16);
            serie[0] = (byte)((serie[0] & 0x7f) | 0x01);
            byte[] sujet = Der.Seq(Der.Set(Der.Seq(Der.Oid(NOM_COMMUN), Der.Utf8(nom))));
            byte[] algoSig = Der.Seq(Der.Oid(SHA256_RSA), Der.Nul());
            var maintenant = DateTime.UtcNow;
            byte[] tbs = Der.Seq(
                Der.Ctx(0, Der.Entier(2)),                                          // X.509 v3
                Der.Entier(serie),
                algoSig,
                sujet,                                                              // émetteur = sujet
                Der.Seq(Der.Date(maintenant.AddDays(-1)), Der.Date(maintenant.AddYears(20))),
                sujet,
                Der.Seq(AlgoRsa(), Der.Bits(Der.Seq(Der.Entier(k.Modulus), Der.Entier(k.Exponent)))));
            return Der.Seq(tbs, algoSig, Der.Bits(rsa.SignData(tbs, "SHA256")));
        }

        public static byte[] ClePrivee(RSAParameters k)   // PKCS#8 PrivateKeyInfo
        {
            byte[] rsa = Der.Seq(Der.Entier(0), Der.Entier(k.Modulus), Der.Entier(k.Exponent), Der.Entier(k.D),
                Der.Entier(k.P), Der.Entier(k.Q), Der.Entier(k.DP), Der.Entier(k.DQ), Der.Entier(k.InverseQ));
            return Der.Seq(Der.Entier(0), AlgoRsa(), Der.Octets(rsa));
        }

        public static byte[] Pkcs12(byte[] cert, byte[] clePrivee)
        {
            byte[] idCle;
            using (var h = SHA1.Create()) idCle = h.ComputeHash(cert);
            byte[] attributs = Der.Set(
                Der.Seq(Der.Oid(NOM_AFFICHE), Der.Set(Der.Bmp("Mumble Identity"))),
                Der.Seq(Der.Oid(ID_CLE_LOCALE), Der.Set(Der.Octets(idCle))));
            byte[] sacCle = Der.Seq(Der.Oid(SAC_CLE), Der.Ctx(0, clePrivee), attributs);
            byte[] sacCert = Der.Seq(Der.Oid(SAC_CERT), Der.Ctx(0, Der.Seq(Der.Oid(CERT_X509), Der.Ctx(0, Der.Octets(cert)))), attributs);
            byte[] coffre = Der.Seq(Der.Seq(Der.Oid(DONNEES), Der.Ctx(0, Der.Octets(Der.Seq(sacCle, sacCert)))));
            // MAC avec le mot de passe vide (BMPString "" = 00 00), comme Mumble à l'export
            byte[] sel = Aleatoire(8);
            byte[] mac;
            using (var h = new HMACSHA1(Kdf(3, new byte[] { 0, 0 }, sel, ITERATIONS, 20))) mac = h.ComputeHash(coffre);
            byte[] donneesMac = Der.Seq(Der.Seq(Der.Seq(Der.Oid(SHA1_OID), Der.Nul()), Der.Octets(mac)), Der.Octets(sel), Der.Entier(ITERATIONS));
            return Der.Seq(Der.Entier(3), Der.Seq(Der.Oid(DONNEES), Der.Ctx(0, Der.Octets(coffre))), donneesMac);
        }

        // Dérivation de clé PKCS#12 (RFC 7292, annexe B.2), avec SHA-1
        public static byte[] Kdf(byte id, byte[] mdp, byte[] sel, int iterations, int n)
        {
            const int v = 64;
            byte[] d = Enumerable.Repeat(id, v).ToArray();
            byte[] i = Etendre(sel, v).Concat(Etendre(mdp, v)).ToArray();
            var res = new List<byte>();
            using (var h = SHA1.Create())
            {
                while (true)
                {
                    byte[] a = h.ComputeHash(d.Concat(i).ToArray());
                    for (int r = 1; r < iterations; r++) a = h.ComputeHash(a);
                    res.AddRange(a);
                    if (res.Count >= n) break;
                    byte[] b = Etendre(a, v);
                    for (int j = 0; j < i.Length; j += v)
                    {
                        int retenue = 1;
                        for (int k = v - 1; k >= 0; k--)
                        {
                            int s = i[j + k] + b[k] + retenue;
                            i[j + k] = (byte)s;
                            retenue = s >> 8;
                        }
                    }
                }
            }
            return res.Take(n).ToArray();
        }

        static byte[] Etendre(byte[] b, int v)
        {
            if (b.Length == 0) return new byte[0];
            var r = new byte[v * ((b.Length + v - 1) / v)];
            for (int k = 0; k < r.Length; k++) r[k] = b[k % b.Length];
            return r;
        }
    }

    // -------------------------------------------------------------------------
    //  Mumble intégré : copie privée du client officiel dans %LOCALAPPDATA%\MorrowveilVoix
    // -------------------------------------------------------------------------
    static class MumbleIntegre
    {
        public const string VERSION = "1.5.939";
        public const string URL = "https://github.com/mumble-voip/mumble/releases/download/v1.5.939/mumble_client-1.5.939.x64.exe";
        public const string SHA256_INSTALLEUR = "a0647c20db59eedaa0e3696246c12d5daf9a2e1f1b15e145341621a9724108fe";
        public const long TAILLE = 49424160;
        // Son 3D, en mètres : pleine voix jusqu'à 3 m, puis Mumble baisse le volume de façon régulière en dB
        // (-6 dB à 10 yards, -15 dB à 20, -33 dB à 40) jusqu'au silence à DIST_MAX. DIST_MAX suit la distance
        // à laquelle le serveur sépare les salons (55 yards par défaut, envoyée par la passerelle : SON3D) :
        // la voix s'éteint doucement avant le changement de salon, sans coupure.
        public const double DIST_MIN = 3.0, DIST_MAX = 50.0;

        public static double DistanceMax(double yards)
        {
            return Math.Max(10.0, Math.Min(100.0, Math.Round(yards * Lien.YARD, 1)));
        }
        // runtime Visual C++ dont mumble.exe a besoin, posé à côté de lui (déploiement « app-local »)
        static readonly string[] DLL_VC = { "msvcp140.dll", "msvcp140_1.dll", "vcruntime140.dll", "vcruntime140_1.dll" };

        public static string Racine { get; set; }   // pour les tests

        public static string Base
        {
            get { return Racine ?? Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "MorrowveilVoix"); }
        }
        public static string Dossier { get { return Path.Combine(Base, "Mumble-" + VERSION); } }
        public static string Exe { get { return Path.Combine(Dossier, "mumble.exe"); } }
        public static string FichierReglages { get { return Path.Combine(Dossier, "mumble_settings.json"); } }
        public static string LinkDll { get { return Path.Combine(Dossier, "plugins", "link.dll"); } }

        public static bool Installe()
        {
            return File.Exists(Path.Combine(Dossier, "morrowveil.ok")) && File.Exists(Exe) && File.Exists(LinkDll)
                && DLL_VC.All(d => File.Exists(Path.Combine(Dossier, d)));
        }

        // --- installation : téléchargement, vérification, extraction (aucun droit administrateur) ---
        public static void Installer(Action<string> progres, string installeurLocal)
        {
            if (!Environment.Is64BitOperatingSystem) throw new InvalidOperationException("Mumble demande Windows 64 bits");
            string travail = Path.Combine(Base, "installation");
            Effacer(travail);
            Directory.CreateDirectory(travail);
            try
            {
                string installeur = Path.Combine(travail, "mumble_client.exe");
                if (installeurLocal != null) File.Copy(installeurLocal, installeur);
                else Telecharger(URL, installeur, progres);
                progres("Vérification de Mumble...");
                if (Sha256(installeur) != SHA256_INSTALLEUR)
                    throw new InvalidDataException("le fichier reçu n'est pas l'installateur officiel de Mumble " + VERSION + " (empreinte différente)");

                // L'installateur officiel (WiX Burn) porte un cabinet : a0 = Mumble (MSI), a1 = runtime Visual C++
                progres("Extraction de Mumble...");
                string paquets = Path.Combine(travail, "paquets");
                Directory.CreateDirectory(paquets);
                string cab = Path.Combine(travail, "paquets.cab");
                ExtraireCabinet(installeur, 1, cab);
                Expand(cab, "a0", paquets);
                Expand(cab, "a1", paquets);
                string msi = Path.Combine(travail, "mumble.msi");
                File.Move(Path.Combine(paquets, "a0"), msi);
                string extrait = Path.Combine(travail, "msi");
                // installation « administrative » : extrait seulement les fichiers, sans rien inscrire dans Windows
                Executer(Path.Combine(Environment.SystemDirectory, "msiexec.exe"),
                    "/a \"" + msi + "\" /qn TARGETDIR=\"" + extrait + "\"", 300000);
                string client = Path.Combine(extrait, "ProgramFiles64Folder", "Mumble", "client");
                if (!File.Exists(Path.Combine(client, "mumble.exe"))) throw new InvalidDataException("mumble.exe absent de l'installateur");

                progres("Préparation du runtime Visual C++...");
                string vcCab = Path.Combine(travail, "vc.cab");
                ExtraireCabinet(Path.Combine(paquets, "a1"), 1, vcCab);
                string vc = Path.Combine(travail, "vc");
                Directory.CreateDirectory(vc);
                Expand(vcCab, "a12", vc);   // cabinet du paquet « vc_runtimeMinimum_x64 »
                string vcDll = Path.Combine(travail, "vcdll");
                Directory.CreateDirectory(vcDll);
                Expand(Path.Combine(vc, "a12"), "*", vcDll);

                string tmp = Dossier + ".tmp";
                Effacer(tmp);
                Directory.CreateDirectory(Path.Combine(tmp, "plugins"));
                foreach (var f in new[] { "mumble.exe", "speexdsp.dll", "renamenoise.dll" })
                    File.Copy(Path.Combine(client, f), Path.Combine(tmp, f));
                // seul le plugin Link : les autres (dont « wow ») lisent la mémoire des jeux et prendraient sa place
                File.Copy(Path.Combine(client, "plugins", "link.dll"), Path.Combine(tmp, "plugins", "link.dll"));
                CopierDossier(Path.Combine(client, "licenses"), Path.Combine(tmp, "licenses"));
                foreach (var dll in DLL_VC)
                {
                    string src = Path.Combine(vcDll, dll + "_amd64");
                    if (!File.Exists(src)) throw new InvalidDataException(dll + " absent du runtime Visual C++");
                    File.Copy(src, Path.Combine(tmp, dll));
                }
                if (File.Exists(FichierReglages)) File.Copy(FichierReglages, Path.Combine(tmp, "mumble_settings.json"));
                File.WriteAllText(Path.Combine(tmp, "morrowveil.ok"), VERSION + "\n");
                Effacer(Dossier);
                Directory.Move(tmp, Dossier);
            }
            finally
            {
                try { Effacer(travail); }
                catch (IOException) { }
                catch (UnauthorizedAccessException) { }
            }
        }

        static void Telecharger(string url, string dest, Action<string> progres)
        {
            ServicePointManager.SecurityProtocol |= (SecurityProtocolType)3072;   // TLS 1.2
            var req = (HttpWebRequest)WebRequest.Create(url);
            req.UserAgent = "MorrowveilVoix/" + Program.VERSION;
            req.Timeout = 30000;
            req.ReadWriteTimeout = 60000;
            using (var rep = req.GetResponse())
            using (var src = rep.GetResponseStream())
            using (var f = File.Create(dest))
            {
                long total = rep.ContentLength > 0 ? rep.ContentLength : TAILLE, recu = 0;
                int dernier = -1, n;
                var buf = new byte[81920];
                while ((n = src.Read(buf, 0, buf.Length)) > 0)
                {
                    f.Write(buf, 0, n);
                    recu += n;
                    if (recu > TAILLE * 2) throw new InvalidDataException("téléchargement anormalement gros");
                    int pc = (int)Math.Min(100, recu * 100 / total);
                    if (pc != dernier)
                    {
                        dernier = pc;
                        progres(string.Format("Téléchargement de Mumble : {0} % ({1} / {2} Mo)", pc, recu / 1048576, total / 1048576));
                    }
                }
            }
        }

        public static string Sha256(string fichier)
        {
            using (var h = SHA256.Create())
            using (var f = File.OpenRead(fichier))
                return string.Concat(h.ComputeHash(f).Select(b => b.ToString("x2")).ToArray());
        }

        // Cabinets Microsoft (« MSCF ») contenus dans un fichier : position et taille
        public static List<long[]> Cabinets(byte[] d)
        {
            var res = new List<long[]>();
            for (int i = 0; i + 36 <= d.Length; i++)
            {
                if (d[i] != 'M' || d[i + 1] != 'S' || d[i + 2] != 'C' || d[i + 3] != 'F' || d[i + 4] != 0 || d[i + 5] != 0
                    || d[i + 6] != 0 || d[i + 7] != 0 || d[i + 24] != 3 || d[i + 25] != 1)
                    continue;
                long taille = BitConverter.ToUInt32(d, i + 8);
                if (taille < 36 || taille > d.Length - i) continue;
                res.Add(new[] { (long)i, taille });
                i += (int)taille - 1;
            }
            return res;
        }

        static void ExtraireCabinet(string fichier, int rang, string dest)
        {
            var d = File.ReadAllBytes(fichier);
            var cabs = Cabinets(d);
            if (cabs.Count <= rang) throw new InvalidDataException("structure de l'installateur inattendue (" + Path.GetFileName(fichier) + ")");
            using (var f = File.Create(dest)) f.Write(d, (int)cabs[rang][0], (int)cabs[rang][1]);
        }

        static void Expand(string cab, string quoi, string dest)
        {
            Executer(Path.Combine(Environment.SystemDirectory, "expand.exe"), "-F:" + quoi + " \"" + cab + "\" \"" + dest + "\"", 120000);
            if (quoi != "*" && !File.Exists(Path.Combine(dest, quoi)))
                throw new InvalidDataException("« " + quoi + " » absent de " + Path.GetFileName(cab));
        }

        static void Executer(string exe, string args, int delai)
        {
            using (var p = Process.Start(new ProcessStartInfo(exe, args) { UseShellExecute = false, CreateNoWindow = true }))
            {
                if (!p.WaitForExit(delai))
                {
                    try { p.Kill(); }
                    catch (InvalidOperationException) { }
                    throw new TimeoutException(Path.GetFileName(exe) + " ne répond pas");
                }
                if (p.ExitCode != 0)
                    throw new InvalidOperationException(Path.GetFileName(exe) + " a échoué (code " + p.ExitCode
                        + (p.ExitCode == 1618 ? " : une autre installation Windows est en cours, réessaie dans un moment" : "") + ")");
            }
        }

        static void CopierDossier(string src, string dest)
        {
            if (!Directory.Exists(src)) return;
            Directory.CreateDirectory(dest);
            foreach (var f in Directory.GetFiles(src)) File.Copy(f, Path.Combine(dest, Path.GetFileName(f)));
        }

        static void Effacer(string dossier)
        {
            if (Directory.Exists(dossier)) Directory.Delete(dossier, true);
        }

        // --- profil Mumble (mumble_settings.json à côté de mumble.exe, passé aussi par -c) ---
        public static string Sha1(string s)
        {
            using (var h = SHA1.Create())
                return string.Concat(h.ComputeHash(Encoding.UTF8.GetBytes(s)).Select(b => b.ToString("x2")).ToArray());
        }

        static JavaScriptSerializer Json()
        {
            return new JavaScriptSerializer { MaxJsonLength = int.MaxValue, RecursionLimit = 512 };
        }

        internal static Dictionary<string, object> Sous(Dictionary<string, object> d, string cle)
        {
            object v;
            var s = d.TryGetValue(cle, out v) ? v as Dictionary<string, object> : null;
            if (s == null)
            {
                s = new Dictionary<string, object>();
                d[cle] = s;
            }
            return s;
        }

        // Notifications de Mumble par type de message (Log::MsgType) : 0x01 journal, 0x02 synthèse vocale,
        // 0x04 bulle, 0x20 limitée si beaucoup de monde. Les arrivées, départs et déplacements (le serveur
        // déplace souvent les joueurs) restent dans le journal, sans bulle.
        public static Dictionary<string, object> Notifications()
        {
            var t = new Dictionary<string, object>();
            for (int i = 0; i <= 31; i++) t[i.ToString(CultureInfo.InvariantCulture)] = 0x27;
            t["2"] = 0x05;
            foreach (int i in new[] { 6, 7, 16, 17, 24, 25, 26, 27 }) t[i.ToString(CultureInfo.InvariantCulture)] = 0x01;
            return t;
        }

        public static void PreparerReglages(string identite, double distMax = DIST_MAX)
        {
            Dictionary<string, object> r = null;
            try
            {
                if (File.Exists(FichierReglages))
                    r = Json().DeserializeObject(File.ReadAllText(FichierReglages, Encoding.UTF8)) as Dictionary<string, object>;
            }
            catch (ArgumentException) { }
            catch (InvalidOperationException) { }
            if (r == null) r = new Dictionary<string, object>();   // réglages de Mumble modifiés par le joueur (micro...) conservés

            r["settings_version"] = 1;
            r["certificate"] = identite;
            r["mumble_has_quit_normally"] = true;
            var divers = Sous(r, "misc");
            divers["audio_wizard_has_been_shown"] = true;   // pas d'assistant : micro par défaut de Windows
            divers["viewed_server_ping_consent_message"] = true;
            string repere = Path.Combine(Dossier, "morrowveil-micro.ok");
            if (!File.Exists(repere))
            {
                // Une seule fois (le joueur peut ensuite changer dans Mumble) : transmission continue. Le mode par
                // défaut de Mumble, « détection de la voix », garde un seuil (pic à -2 dB) que son assistant règle
                // normalement : sans lui, seul un cri passe. Seuils raisonnables aussi pour qui repasse en détection
                // de la voix : niveau = 1 + dB/96, parole au-dessus de -34 dB, silence sous -43 dB.
                var audio = Sous(r, "audio");
                audio["transmit_mode"] = "Continuous";
                audio["vad_mode"] = "Amplitude";
                audio["vad_min"] = 0.55;
                audio["vad_max"] = 0.65;
                File.WriteAllText(repere, "transmission continue et seuils de détection de la voix proposés une fois\n");
            }
            var ui = Sous(r, "ui");
            ui["hide_in_tray"] = true;
            ui["quit_behavior"] = "AlwaysQuit";
            ui["send_usage_statistics"] = false;
            ui["disable_public_server_list"] = true;   // pas de liste publique : ni question ni envoi de ton adresse IP
            var maj = Sous(r, "update");
            maj["check_for_updates"] = false;
            maj["check_for_plugin_updates"] = false;
            var pa = Sous(r, "positional_audio");
            pa["enable_positional_audio"] = true;
            pa["transmit_position"] = true;
            pa["minimum_distance"] = DIST_MIN;
            pa["maximum_distance"] = distMax;
            pa["minimum_volume"] = 0.0;
            if (!pa.ContainsKey("bloom")) pa["bloom"] = 0.5;
            string repere3d = Path.Combine(Dossier, "morrowveil-3d.ok");
            if (!File.Exists(repere3d))
            {
                // Une seule fois : mode casque. Sinon Mumble place deux enceintes devant toi (gauche/droite
                // à demi) : la séparation gauche-droite est faible et une voix derrière toi tombe presque à
                // zéro. En mode casque : à gauche = oreille gauche, derrière = les deux oreilles à moitié.
                pa["use_headphone_mode"] = true;
                File.WriteAllText(repere3d, "mode casque du son 3D proposé une fois\n");
            }
            // Mumble indexe ses plugins par SHA-1 du chemin (séparateurs « / » de Qt) ; on écrit les deux formes
            var plugins = new Dictionary<string, object>();
            string dll = Path.GetFullPath(LinkDll);
            foreach (var variante in new[] { dll.Replace('\\', '/'), dll })
            {
                plugins[Sha1(variante)] = new Dictionary<string, object> {
                    { "path", variante }, { "enabled", true }, { "positional_data_enabled", true }, { "keyboard_monitoring_allowed", false } };
            }
            r["plugins"] = plugins;
            Sous(r, "messages")["traits"] = Notifications();

            string tmp = FichierReglages + ".tmp";
            File.WriteAllText(tmp, Json().Serialize(r), new UTF8Encoding(false));
            if (File.Exists(FichierReglages)) File.Replace(tmp, FichierReglages, null);
            else File.Move(tmp, FichierReglages);
        }

        public static string Url(string hote, string port, string nom, string mdp, string salon)
        {
            return string.Format("mumble://{0}:{1}@{2}:{3}/{4}?version=1.2.0&title=Morrowveil",
                Uri.EscapeDataString(nom), Uri.EscapeDataString(mdp ?? ""), hote, port, Uri.EscapeDataString(salon ?? ""));
        }

        // --- processus et fenêtres ---
        [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
        struct STARTUPINFO
        {
            public int cb;
            public string lpReserved, lpDesktop, lpTitle;
            public int dwX, dwY, dwXSize, dwYSize, dwXCountChars, dwYCountChars, dwFillAttribute, dwFlags;
            public short wShowWindow, cbReserved2;
            public IntPtr lpReserved2, hStdInput, hStdOutput, hStdError;
        }

        [StructLayout(LayoutKind.Sequential)]
        struct PROCESS_INFORMATION
        {
            public IntPtr hProcess, hThread;
            public int dwProcessId, dwThreadId;
        }

        delegate bool EnumProc(IntPtr h, IntPtr l);

        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        static extern bool CreateProcess(string app, StringBuilder cmd, IntPtr pa, IntPtr ta, bool heriter, int flags,
            IntPtr env, string dossier, ref STARTUPINFO si, out PROCESS_INFORMATION pi);
        [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
        [DllImport("user32.dll")] static extern bool EnumWindows(EnumProc f, IntPtr l);
        [DllImport("user32.dll")] static extern int GetWindowThreadProcessId(IntPtr h, out int pid);
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int n);
        [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
        [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
        [DllImport("user32.dll")] static extern bool PostMessage(IntPtr h, int msg, IntPtr w, IntPtr l);
        [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr h, int cmd);
        [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr h);
        [DllImport("user32.dll")] static extern IntPtr GetWindow(IntPtr h, int cmd);

        public sealed class Fen
        {
            public IntPtr H;
            public string Classe, Titre;
            public bool Visible, Dialogue;   // Dialogue : fenêtre qui a une propriétaire (boîte de dialogue, question)
            public bool Qt { get { return Classe.StartsWith("Qt") && Classe.EndsWith("QWindowIcon"); } }
            public override string ToString()
            {
                return string.Format("[{0}] « {1} »{2}{3}", Classe, Titre, Dialogue ? " dialogue" : "", Visible ? " visible" : "");
            }
        }

        // Lance Mumble réduit et sans prendre le focus (le jeu reste au premier plan) ; -m : une instance
        // à part, même si le joueur a un autre Mumble ouvert ; -c : notre profil
        public static Process Lancer(string url)
        {
            var cmd = new StringBuilder("\"" + Exe + "\" -m -c \"" + FichierReglages + "\"");
            if (url != null) cmd.Append(" \"" + url + "\"");
            var si = new STARTUPINFO();
            si.cb = Marshal.SizeOf(si);
            si.dwFlags = 1;          // STARTF_USESHOWWINDOW
            si.wShowWindow = 7;      // SW_SHOWMINNOACTIVE
            PROCESS_INFORMATION pi;
            if (!CreateProcess(null, cmd, IntPtr.Zero, IntPtr.Zero, false, 0, IntPtr.Zero, Dossier, ref si, out pi))
                throw new Win32Exception();
            try { return Process.GetProcessById(pi.dwProcessId); }
            finally
            {
                CloseHandle(pi.hThread);
                CloseHandle(pi.hProcess);
            }
        }

        // Notre Mumble s'il tourne déjà (par exemple après un redémarrage de l'appli)
        public static Process Trouver()
        {
            string notre = Path.GetFullPath(Exe);
            Process res = null;
            foreach (var p in Process.GetProcessesByName("mumble"))
            {
                string chemin = null;
                try { chemin = Recherche.CheminProcessus(p); }
                catch (InvalidOperationException) { }
                if (res == null && chemin != null && string.Equals(Path.GetFullPath(chemin), notre, StringComparison.OrdinalIgnoreCase)) res = p;
                else p.Dispose();
            }
            return res;
        }

        public static List<Fen> Fenetres(int pid)
        {
            var res = new List<Fen>();
            EnumWindows((h, l) =>
            {
                int p;
                GetWindowThreadProcessId(h, out p);
                if (p == pid)
                {
                    var c = new StringBuilder(256);
                    var t = new StringBuilder(512);
                    GetClassName(h, c, c.Capacity);
                    GetWindowText(h, t, t.Capacity);
                    res.Add(new Fen { H = h, Classe = c.ToString(), Titre = t.ToString(), Visible = IsWindowVisible(h),
                                      Dialogue = GetWindow(h, 4) != IntPtr.Zero });   // GW_OWNER
                }
                return true;
            }, IntPtr.Zero);
            return res;
        }

        // Fenêtre principale de Mumble : fenêtre Qt sans propriétaire dont le titre commence par « Mumble »
        // (ses questions portent aussi le titre « Mumble », mais elles lui appartiennent)
        public static Fen Principale(Process p)
        {
            return Fenetres(p.Id).FirstOrDefault(f => f.Qt && !f.Dialogue && f.Titre.StartsWith("Mumble", StringComparison.Ordinal));
        }

        // Boîtes de dialogue de Mumble à l'écran ; la première fois, c'est la question
        // « accepter le certificat du serveur ? »
        public static List<Fen> Questions(Process p)
        {
            return Fenetres(p.Id).Where(f => f.Qt && f.Dialogue && f.Visible).ToList();
        }

        public static bool Question(Process p)
        {
            return Questions(p).Count > 0;
        }

        // Montre la fenêtre de Mumble rangée près de l'horloge : un second mumble.exe (sans -m) demande
        // à l'instance ouverte de se montrer (requête « focus » de Mumble), puis se ferme aussitôt
        public static bool Montrer(Process p)
        {
            if (p == null || Principale(p) == null) return false;
            try
            {
                using (var second = Process.Start(new ProcessStartInfo(Exe, "-c \"" + FichierReglages + "\"")
                    { UseShellExecute = false, WorkingDirectory = Dossier }))
                {
                    second.WaitForExit(5000);
                }
            }
            catch (Win32Exception) { return false; }
            var f = Principale(p);
            if (f != null && f.Visible) SetForegroundWindow(f.H);
            return f != null && f.Visible;
        }

        // Ferme Mumble proprement (il enregistre ses réglages et quitte le serveur), sinon de force
        public static void Fermer(Process p, int delai)
        {
            try
            {
                if (p.HasExited) return;
                // une question ouverte bloque la fermeture : on la ferme d'abord (équivaut à « Non » / Échap)
                foreach (var q in Questions(p)) PostMessage(q.H, 0x0010, IntPtr.Zero, IntPtr.Zero);   // WM_CLOSE
                if (Question(p)) Thread.Sleep(400);
                var f = Principale(p);
                if (f != null) PostMessage(f.H, 0x0010, IntPtr.Zero, IntPtr.Zero);
                if (f == null || !p.WaitForExit(delai)) p.Kill();
                p.WaitForExit(3000);
            }
            catch (InvalidOperationException) { }
            catch (Win32Exception) { }
        }
    }

    // -------------------------------------------------------------------------
    //  Passerelle : connexion TCP au pont (une ligne = un message, champs séparés par tabulation)
    // -------------------------------------------------------------------------
    sealed class Passerelle
    {
        readonly Action<string[]> recevoir;
        readonly object verrou = new object();
        readonly ManualResetEvent arretEvt = new ManualResetEvent(false);
        Thread fil;
        TcpClient tcp;
        StreamWriter ecr;
        Cle cle;

        public Passerelle(Action<string[]> recevoir)
        {
            this.recevoir = recevoir;
        }

        public void Demarrer(Cle c)
        {
            Arreter();
            cle = c;
            arretEvt.Reset();
            fil = new Thread(Boucle) { IsBackground = true, Name = "passerelle" };
            fil.Start();
        }

        public void Arreter()
        {
            arretEvt.Set();
            lock (verrou)
            {
                if (tcp != null) tcp.Close();
            }
            if (fil != null && fil != Thread.CurrentThread) fil.Join(3000);
            fil = null;
        }

        public void Envoyer(string ligne)
        {
            lock (verrou)
            {
                if (ecr == null) return;
                try { ecr.WriteLine(ligne); }
                catch (IOException) { }
                catch (ObjectDisposedException) { }
            }
        }

        void Boucle()
        {
            int attente = 2000;
            while (!arretEvt.WaitOne(0))
            {
                try
                {
                    using (var t = new TcpClient())
                    {
                        lock (verrou) tcp = t;
                        var ar = t.BeginConnect(cle.Hote, cle.Port, null, null);
                        if (!ar.AsyncWaitHandle.WaitOne(8000)) throw new IOException("serveur injoignable (délai dépassé)");
                        t.EndConnect(ar);
                        t.NoDelay = true;
                        var flux = t.GetStream();
                        flux.ReadTimeout = 60000;
                        var lec = new StreamReader(flux, new UTF8Encoding(false));
                        lock (verrou) ecr = new StreamWriter(flux, new UTF8Encoding(false)) { AutoFlush = true, NewLine = "\n" };
                        Envoyer("HELLO\t1\t" + cle.Code + "\tappli-" + Program.VERSION);
                        string l;
                        while (!arretEvt.WaitOne(0) && (l = lec.ReadLine()) != null)
                        {
                            var p = l.Split('\t');
                            if (p[0] == "OK") attente = 2000;
                            if (p[0] == "ERR") attente = 30000;
                            recevoir(p);
                        }
                    }
                    recevoir(new[] { "_FIN", "connexion fermée par le serveur" });
                }
                catch (Exception e)
                {
                    if (!(e is IOException || e is SocketException || e is ObjectDisposedException || e is InvalidOperationException))
                        recevoir(new[] { "_FIN", e.GetType().Name + " : " + e.Message });
                    else
                        recevoir(new[] { "_FIN", e.Message });
                }
                finally
                {
                    lock (verrou)
                    {
                        tcp = null;
                        ecr = null;
                    }
                }
                if (arretEvt.WaitOne(attente)) break;
                attente = Math.Min(attente * 2, 30000);
            }
        }
    }

    // -------------------------------------------------------------------------
    //  L'application (icône près de l'horloge + petite fenêtre)
    // -------------------------------------------------------------------------
    sealed class Appli : ApplicationContext
    {
        readonly NotifyIcon icone;
        readonly ToolStripMenuItem miEtat, miAuto;
        readonly Fenetre fenetre;
        readonly Passerelle passerelle;
        readonly Lien lien = new Lien();
        readonly System.Windows.Forms.Timer rapide, lent;
        readonly Dictionary<string, string> reglages;
        Cle cle;
        bool auto = true;

        // passerelle
        bool connecte;
        string erreur = "";
        bool enJeu;
        string nomPerso, hoteMumble, portMumble, mdpMumble, salonAccueil;
        string etatVoix = "", salonVoix = "";
        float[] depart, cible, rendu;
        float oDepart, oCible, oRendue;
        double distMax = MumbleIntegre.DIST_MAX;
        string contexte = "";
        DateTime tCible;
        bool lienSignale;
        DateTime dernierPing = DateTime.Now;

        // Mumble intégré
        bool installe;
        volatile string installation;   // progression, null si aucune installation en cours
        string erreurInstallation;
        Process mumble;
        string nomLance;
        DateTime dernierLancement = DateTime.MinValue;
        bool fermeParJoueur, attenteSignalee, questionSignalee;

        public Appli(string[] args)
        {
            reglages = Reglages.Lire();
            string v;
            auto = !(reglages.TryGetValue("auto", out v) && v == "0");
            cle = Cle.Lire(args.Length > 0 ? string.Join(" ", args) : null);
            if (cle == null && reglages.TryGetValue("cle", out v)) cle = Cle.Lire(v);

            fenetre = new Fenetre(this);
            var poignee = fenetre.Handle;   // crée la fenêtre : les messages de la passerelle passent par elle

            var menu = new ContextMenuStrip();
            miEtat = new ToolStripMenuItem("Morrowveil Voix") { Enabled = false };
            menu.Items.Add(miEtat);
            menu.Items.Add(new ToolStripSeparator());
            menu.Items.Add("Ouvrir la fenêtre", null, (s, e) => Montrer());
            menu.Items.Add("Afficher Mumble (micro, volume)", null, (s, e) => AfficherMumble());
            menu.Items.Add("Reconnecter Mumble", null, (s, e) => Reconnecter());
            miAuto = new ToolStripMenuItem("Connecter Mumble automatiquement") { Checked = auto, CheckOnClick = true };
            miAuto.CheckedChanged += (s, e) => DefinirAuto(miAuto.Checked);
            menu.Items.Add(miAuto);
            menu.Items.Add(new ToolStripSeparator());
            menu.Items.Add("Quitter (ferme aussi Mumble)", null, (s, e) => Quitter());

            icone = new NotifyIcon { Icon = Dessin.Icone(), Text = "Morrowveil Voix", Visible = true, ContextMenuStrip = menu };
            icone.DoubleClick += (s, e) => Montrer();

            passerelle = new Passerelle(p => { try { fenetre.BeginInvoke(new Action(() => Recevoir(p))); } catch (InvalidOperationException) { } });

            rapide = new System.Windows.Forms.Timer { Interval = 50 };
            rapide.Tick += (s, e) => EcrireLien();
            rapide.Start();
            lent = new System.Windows.Forms.Timer { Interval = 1000 };
            lent.Tick += (s, e) => Surveiller();
            lent.Start();

            installe = MumbleIntegre.Installe();
            if (!installe) InstallerMumble();

            if (cle == null) cle = Recherche.PressePapiers() ?? Recherche.SavedVariables();
            if (cle != null)
            {
                Enregistrer(cle);
                passerelle.Demarrer(cle);
                if (installe) Bulle("Morrowveil Voix est lancé. Je connecte Mumble dès que ton personnage est en jeu.");
            }
            else
            {
                Montrer();
            }
            Surveiller();
        }

        public Cle CleActuelle { get { return cle; } }
        public bool Auto { get { return auto; } }

        public void DefinirAuto(bool v)
        {
            auto = v;
            if (miAuto.Checked != v) miAuto.Checked = v;
            reglages["auto"] = v ? "1" : "0";
            Reglages.Ecrire(reglages);
            fenetre.Rafraichir();
        }

        public bool ChangerCle(string texte)
        {
            var c = Cle.Lire(texte);
            if (c == null) return false;
            Enregistrer(c);
            Deconnecte();
            passerelle.Demarrer(c);
            return true;
        }

        void Enregistrer(Cle c)
        {
            cle = c;
            reglages["cle"] = c.ToString();
            Reglages.Ecrire(reglages);
        }

        string IdentiteMumble()
        {
            string v;
            if (!reglages.TryGetValue("identite", out v) || v.Length < 500)
            {
                v = Identite.Nouvelle("Morrowveil");
                reglages["identite"] = v;
                Reglages.Ecrire(reglages);
            }
            return v;
        }

        void Montrer()
        {
            fenetre.Rafraichir();
            fenetre.Show();
            fenetre.WindowState = FormWindowState.Normal;
            fenetre.Activate();
        }

        void Bulle(string texte)
        {
            icone.BalloonTipTitle = "Morrowveil Voix";
            icone.BalloonTipText = texte;
            icone.ShowBalloonTip(6000);
        }

        void Deconnecte()
        {
            connecte = false;
            enJeu = false;
            etatVoix = salonVoix = "";
            cible = depart = rendu = null;
        }

        // --- installation de Mumble (une fois, en arrière-plan) ---
        public void InstallerMumble()
        {
            if (installation != null) return;
            installation = "Préparation de Mumble...";
            erreurInstallation = null;
            Bulle("Première utilisation : je télécharge Mumble (47 Mo, depuis son site officiel) et je le prépare. Rien à faire.");
            var t = new Thread(() =>
            {
                string err = null;
                try { MumbleIntegre.Installer(s => installation = s, null); }
                catch (Exception e) { err = e.Message; }
                try { fenetre.BeginInvoke(new Action(() => FinInstallation(err))); }
                catch (InvalidOperationException) { }
            }) { IsBackground = true, Name = "installation" };
            t.Start();
        }

        void FinInstallation(string err)
        {
            installation = null;
            installe = MumbleIntegre.Installe();
            if (err != null || !installe)
            {
                erreurInstallation = "Préparation de Mumble impossible : " + (err ?? "fichiers manquants")
                    + ". Vérifie ta connexion internet, puis bouton Réessayer.";
                Bulle(erreurInstallation);
                Montrer();
            }
            else
            {
                Bulle("Mumble est prêt. Il se connecte tout seul quand ton personnage est en jeu.");
            }
            Surveiller();
        }

        // --- messages de la passerelle ---
        void Recevoir(string[] p)
        {
            switch (p[0])
            {
                case "OK":
                    connecte = true;
                    erreur = "";
                    break;
                case "ERR":
                    erreur = p.Length > 1 && p[1] == "code_change"
                        ? "Code remplacé en jeu (.voix reset) : copie la nouvelle clé depuis le panneau /voix."
                        : "Code inconnu du serveur : vérifie la clé (panneau /voix en jeu).";
                    Deconnecte();
                    Montrer();
                    break;
                case "_FIN":
                    if (connecte) erreur = "Connexion au serveur perdue, nouvel essai...";
                    else if (erreur == "" || erreur.StartsWith("Serveur")) erreur = "Serveur injoignable (" + (p.Length > 1 ? p[1] : "?") + "), nouvel essai...";
                    Deconnecte();
                    break;
                case "MUMBLE":
                    if (p.Length >= 6)
                    {
                        hoteMumble = p[1];
                        portMumble = p[2];
                        if (p[3] != nomPerso) fermeParJoueur = false;
                        nomPerso = p[3];
                        mdpMumble = p[4];
                        salonAccueil = p[5];
                        enJeu = true;
                    }
                    break;
                case "POS":
                    if (p.Length >= 6) Position(p);
                    break;
                case "SON3D":
                    // distance (yards) où le serveur sépare les salons : la voix s'éteint juste avant
                    double yards;
                    if (p.Length >= 2 && double.TryParse(p[1], NumberStyles.Float, CultureInfo.InvariantCulture, out yards))
                        distMax = MumbleIntegre.DistanceMax(yards);
                    break;
                case "HORS":
                    enJeu = false;
                    cible = depart = rendu = null;
                    etatVoix = salonVoix = "";
                    break;
                case "VOIX":
                    etatVoix = p.Length > 1 ? p[1] : "";
                    salonVoix = p.Length > 2 ? p[2] : "";
                    if (etatVoix == "lie") attenteSignalee = false;
                    break;
            }
            fenetre.Rafraichir();
            MajIcone();
        }

        void Position(string[] p)
        {
            float x, y, z, o;
            var ci = CultureInfo.InvariantCulture;
            if (!float.TryParse(p[2], NumberStyles.Float, ci, out x) || !float.TryParse(p[3], NumberStyles.Float, ci, out y)
                || !float.TryParse(p[4], NumberStyles.Float, ci, out z) || !float.TryParse(p[5], NumberStyles.Float, ci, out o))
                return;
            var nouvelle = Lien.Position(x, y, z);
            bool saut = rendu == null || p[1] != contexte || Distance(rendu, nouvelle) > 30f;
            depart = saut ? nouvelle : rendu;
            cible = nouvelle;
            oDepart = saut ? o : oRendue;
            oCible = o;
            contexte = p[1];
            tCible = DateTime.Now;
            enJeu = true;
        }

        static float Distance(float[] a, float[] b)
        {
            float dx = a[0] - b[0], dy = a[1] - b[1], dz = a[2] - b[2];
            return (float)Math.Sqrt(dx * dx + dy * dy + dz * dz);
        }

        // --- son 3D : 20 fois par seconde ---
        void EcrireLien()
        {
            try
            {
                if (enJeu && cible != null && nomPerso != null)
                {
                    float t = (float)Math.Min(1.0, (DateTime.Now - tCible).TotalMilliseconds / 220.0);
                    rendu = new[] { depart[0] + (cible[0] - depart[0]) * t, depart[1] + (cible[1] - depart[1]) * t,
                                    depart[2] + (cible[2] - depart[2]) * t };
                    oRendue = Lien.Angle(oDepart, oCible, t);
                    lien.Ecrire(rendu, Lien.Direction(oRendue), nomPerso, contexte);
                }
                else if (lien.Actif)
                {
                    lien.Couper();
                }
            }
            catch (Exception e)
            {
                erreur = "Mémoire MumbleLink indisponible : " + e.Message;
            }
            bool mumbleEnCours = mumble != null;
            bool actif = lien.Actif && mumbleEnCours;
            if (actif != lienSignale || (DateTime.Now - dernierPing).TotalSeconds >= 20)
            {
                lienSignale = actif;
                dernierPing = DateTime.Now;
                passerelle.Envoyer("ETAT\t" + (mumbleEnCours ? "1" : "0") + "\t" + (actif ? "1" : "0"));
                passerelle.Envoyer("PING");
            }
        }

        // --- surveillance : 1 fois par seconde ---
        void Surveiller()
        {
            if (cle == null)
            {
                var c = Recherche.PressePapiers();
                if (c != null)
                {
                    Enregistrer(c);
                    passerelle.Demarrer(c);
                    Bulle("Clé trouvée dans le presse-papiers : connexion au serveur.");
                }
            }

            if (mumble != null)
            {
                bool fini;
                try { fini = mumble.HasExited; }
                catch (InvalidOperationException) { fini = true; }
                if (fini)
                {
                    mumble.Dispose();
                    mumble = null;
                    nomLance = null;
                    if (enJeu)
                    {
                        fermeParJoueur = true;
                        Bulle("Mumble a été fermé : je ne le relance pas. Clic droit sur mon icône > Reconnecter Mumble pour revenir.");
                    }
                }
            }
            if (mumble == null && installe) mumble = MumbleIntegre.Trouver();   // laissé ouvert par une session précédente

            double depuis = (DateTime.Now - dernierLancement).TotalSeconds;
            if (auto && installe && installation == null && enJeu && hoteMumble != null && nomPerso != null && !fermeParJoueur)
            {
                if (mumble == null)
                {
                    if (depuis > 20) LancerMumble();
                }
                else if (nomLance != nomPerso && depuis > 10)
                {
                    // autre personnage (ou Mumble resté ouvert d'avant) : reconnexion sous le bon nom
                    FermerMumble();
                    LancerMumble();
                }
                else if (MumbleIntegre.Question(mumble))
                {
                    // une boîte de Mumble attend le joueur : la première fois, c'est le certificat du serveur
                    if (!questionSignalee && etatVoix != "lie")
                        Bulle("Mumble te pose une question (Alt+Tab si tu ne la vois pas). La première fois, il demande d'accepter le certificat du serveur Morrowveil : réponds Oui.");
                    questionSignalee = true;
                }
                else
                {
                    questionSignalee = false;
                    if (etatVoix == "absent" && depuis > 45 && !attenteSignalee)
                    {
                        attenteSignalee = true;
                        Bulle("Mumble n'arrive pas à se connecter au serveur vocal. Clic droit sur mon icône > Afficher Mumble pour voir son message.");
                    }
                }
            }
            fenetre.Rafraichir();
            MajIcone();
        }

        void LancerMumble()
        {
            try
            {
                MumbleIntegre.PreparerReglages(IdentiteMumble(), distMax);
                mumble = MumbleIntegre.Lancer(MumbleIntegre.Url(hoteMumble, portMumble, nomPerso, mdpMumble, salonAccueil));
                nomLance = nomPerso;
                attenteSignalee = questionSignalee = false;
                erreur = "";
            }
            catch (Exception e)
            {
                erreur = "Lancement de Mumble impossible : " + e.Message;
            }
            dernierLancement = DateTime.Now;
        }

        void FermerMumble()
        {
            if (mumble == null) return;
            MumbleIntegre.Fermer(mumble, 5000);
            mumble.Dispose();
            mumble = null;
            nomLance = null;
        }

        public void AfficherMumble()
        {
            if (mumble != null && MumbleIntegre.Montrer(mumble)) return;
            if (mumble == null) Reconnecter();
            else Bulle("Fenêtre de Mumble introuvable : clique sur l'icône de Mumble près de l'horloge.");
        }

        public void Reconnecter()
        {
            if (!installe)
            {
                if (installation == null) InstallerMumble();
                else Bulle("Mumble est en cours de préparation, encore un instant.");
                return;
            }
            if (hoteMumble == null || nomPerso == null || !enJeu)
            {
                Bulle("Connecte d'abord ton personnage en jeu (voix activée) : Mumble suivra tout seul.");
                return;
            }
            fermeParJoueur = false;
            FermerMumble();
            LancerMumble();
        }

        public bool Installe { get { return installe; } }
        public bool InstallationEnCours { get { return installation != null; } }

        public string Resume()
        {
            var sb = new StringBuilder();
            if (cle == null) sb.AppendLine("Clé : aucune. Copie-la en jeu (panneau /voix de l'addon MorrowveilVoix) ou colle-la ci-dessus.");
            else sb.AppendLine("Serveur : " + cle.Hote + ":" + cle.Port + (connecte ? " (connecté)" : " (non connecté)"));
            if (connecte)
            {
                sb.AppendLine(enJeu && nomPerso != null ? "Personnage en jeu : " + nomPerso : "Aucun personnage en jeu avec la voix active.");
                if (enJeu) sb.AppendLine("Voix : " + TexteEtat() + (salonVoix != "" ? " (" + salonVoix + ")" : ""));
            }
            string inst = installation;
            if (inst != null) sb.AppendLine("Mumble : " + inst);
            else if (!installe) sb.AppendLine(erreurInstallation ?? "Mumble : pas encore préparé.");
            else if (mumble != null) sb.AppendLine("Mumble " + MumbleIntegre.VERSION + " : lancé" + (nomLance != null ? " sous le nom " + nomLance : "") + ", son 3D actif.");
            else sb.AppendLine("Mumble " + MumbleIntegre.VERSION + " : prêt, " + (fermeParJoueur ? "fermé par toi (Reconnecter pour revenir)." : "se lance quand ton personnage est en jeu."));
            sb.AppendLine("Son 3D : " + (lien.Actif ? "position envoyée à Mumble" : "en attente du personnage"));
            if (erreur != "") sb.AppendLine(erreur);
            return sb.ToString();
        }

        string TexteEtat()
        {
            switch (etatVoix)
            {
                case "lie": return "connecté";
                case "attente": return "placement en cours";
                case "absent": return "Mumble pas connecté";
                case "conflit": return "nom lié à un autre ordinateur : .voix reset en jeu";
                case "mumble_hs": return "serveur Mumble injoignable";
                default: return "en attente";
            }
        }

        void MajIcone()
        {
            string t = installation != null ? "préparation de Mumble" : !connecte ? "déconnecté" : !enJeu ? "hors jeu" : TexteEtat();
            string texte = "Morrowveil Voix : " + t;
            icone.Text = texte.Length > 63 ? texte.Substring(0, 63) : texte;
            miEtat.Text = texte;
        }

        public void Quitter()
        {
            rapide.Stop();
            lent.Stop();
            FermerMumble();
            passerelle.Arreter();
            lien.Dispose();
            icone.Visible = false;
            icone.Dispose();
            fenetre.Fermer();
            ExitThread();
        }
    }

    // -------------------------------------------------------------------------
    //  Fenêtre d'état
    // -------------------------------------------------------------------------
    sealed class Fenetre : Form
    {
        readonly Appli appli;
        readonly TextBox champCle;
        readonly Label etat;
        readonly CheckBox caseAuto;
        readonly Button bMumble, bReessayer;
        bool fermer;

        public Fenetre(Appli appli)
        {
            this.appli = appli;
            Text = "Morrowveil Voix";
            Icon = Dessin.Icone();
            FormBorderStyle = FormBorderStyle.FixedDialog;
            MaximizeBox = false;
            StartPosition = FormStartPosition.CenterScreen;
            ClientSize = new Size(520, 300);
            Font = new Font("Segoe UI", 9f);

            var titre = new Label { Text = "Voix de proximité Morrowveil", Font = new Font("Segoe UI", 13f, FontStyle.Bold),
                                    ForeColor = Color.FromArgb(110, 80, 190), Location = new Point(16, 12), AutoSize = true };
            var aide = new Label { Text = "Clé de connexion (en jeu : panneau /voix de l'addon, champ « Son 3D ») :",
                                   Location = new Point(16, 50), AutoSize = true };
            champCle = new TextBox { Location = new Point(16, 72), Width = 390 };
            var bCle = new Button { Text = "Enregistrer", Location = new Point(414, 70), Width = 90 };
            bCle.Click += (s, e) =>
            {
                if (!appli.ChangerCle(champCle.Text))
                    MessageBox.Show(this, "Clé non reconnue. Elle ressemble à mvvoix://adresse:64740/ABCD-EFGH.", "Morrowveil Voix");
                Rafraichir();
            };
            etat = new Label { Location = new Point(16, 108), Size = new Size(488, 120), BorderStyle = BorderStyle.FixedSingle,
                               Padding = new Padding(6), BackColor = Color.FromArgb(250, 248, 255) };
            caseAuto = new CheckBox { Text = "Connecter Mumble automatiquement quand mon personnage est en jeu",
                                      Location = new Point(16, 236), AutoSize = true };
            caseAuto.CheckedChanged += (s, e) => { if (caseAuto.Checked != appli.Auto) appli.DefinirAuto(caseAuto.Checked); };
            bMumble = new Button { Text = "Afficher Mumble", Location = new Point(16, 262), Width = 130 };
            bMumble.Click += (s, e) => appli.AfficherMumble();
            var bReco = new Button { Text = "Reconnecter", Location = new Point(154, 262), Width = 110 };
            bReco.Click += (s, e) => appli.Reconnecter();
            bReessayer = new Button { Text = "Réessayer", Location = new Point(272, 262), Width = 100, Visible = false };
            bReessayer.Click += (s, e) => appli.InstallerMumble();
            var bMasquer = new Button { Text = "Masquer", Location = new Point(414, 262), Width = 90 };
            bMasquer.Click += (s, e) => Hide();
            Controls.AddRange(new Control[] { titre, aide, champCle, bCle, etat, caseAuto, bMumble, bReco, bReessayer, bMasquer });
        }

        public void Rafraichir()
        {
            if (!IsHandleCreated) return;
            etat.Text = appli.Resume();
            caseAuto.Checked = appli.Auto;
            bReessayer.Visible = !appli.Installe && !appli.InstallationEnCours;
            if (!champCle.Focused && appli.CleActuelle != null) champCle.Text = appli.CleActuelle.ToString();
        }

        public void Fermer()
        {
            fermer = true;
            Close();
        }

        protected override void OnFormClosing(FormClosingEventArgs e)
        {
            if (!fermer && e.CloseReason == CloseReason.UserClosing)
            {
                e.Cancel = true;
                Hide();
                return;
            }
            base.OnFormClosing(e);
        }
    }

    static class Dessin
    {
        static Icon icone;

        public static Icon Icone()
        {
            if (icone != null) return icone;
            using (var bmp = new Bitmap(32, 32))
            {
                using (var g = Graphics.FromImage(bmp))
                {
                    g.SmoothingMode = System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
                    g.TextRenderingHint = System.Drawing.Text.TextRenderingHint.AntiAliasGridFit;
                    g.Clear(Color.Transparent);
                    using (var fond = new SolidBrush(Color.FromArgb(96, 64, 170))) g.FillEllipse(fond, 1, 1, 30, 30);
                    using (var bord = new Pen(Color.FromArgb(200, 180, 255), 2f)) g.DrawEllipse(bord, 2, 2, 28, 28);
                    using (var f = new Font("Georgia", 15f, FontStyle.Bold, GraphicsUnit.Pixel))
                    using (var blanc = new SolidBrush(Color.White))
                    {
                        var sf = new StringFormat { Alignment = StringAlignment.Center, LineAlignment = StringAlignment.Center };
                        g.DrawString("V", f, blanc, new RectangleF(0, 1, 32, 32), sf);
                    }
                }
                icone = Icon.FromHandle(bmp.GetHicon());
            }
            return icone;
        }
    }

#if TESTS
    // -------------------------------------------------------------------------
    //  Auto-tests : compiler.bat tests
    //    MorrowveilVoix-tests.exe                          tests rapides
    //    MorrowveilVoix-tests.exe identite <fichier.p12>   écrit une identité (à vérifier avec openssl)
    //    MorrowveilVoix-tests.exe installer <racine> [installeur local]
    //    MorrowveilVoix-tests.exe mumble <racine> [url]    lance le Mumble intégré, liste ses fenêtres, le ferme
    // -------------------------------------------------------------------------
    static class Tests
    {
        static int echecs;

        static void Verifier(bool ok, string quoi)
        {
            Console.WriteLine((ok ? "  ok    " : "  ECHEC ") + quoi);
            if (!ok) echecs++;
        }

        public static int Lancer(string[] args)
        {
            Console.OutputEncoding = Encoding.UTF8;
            if (args.Length >= 2 && args[0] == "passerelle") return TestPasserelle(args[1], args.Length > 2 ? int.Parse(args[2]) : 4);
            if (args.Length >= 1 && args[0] == "lien-continu") return LienContinu();
            if (args.Length >= 3 && args[0] == "son3d") return TestSon3D(args[1], args[2]);
            if (args.Length >= 2 && args[0] == "identite")
            {
                File.WriteAllBytes(args[1], Convert.FromBase64String(Identite.Nouvelle("Morrowveil")));
                return 0;
            }
            if (args.Length >= 2 && args[0] == "installer") return TestInstaller(args[1], args.Length > 2 ? args[2] : null);
            if (args.Length >= 2 && args[0] == "mumble") return TestMumble(args[1], args.Length > 2 ? args[2] : null);
            if (args.Length >= 3 && args[0] == "fermer-cache") return TestFermerCache(args[1], args[2]);
            if (args.Length >= 4 && args[0] == "appli") return TestAppli(args[1], int.Parse(args[2]), args[3]);

            Console.WriteLine("Clé :");
            var c = Cle.Lire("blabla mvvoix://51.68.10.2:64740/abcd-ef23 fin");
            Verifier(c != null && c.Hote == "51.68.10.2" && c.Port == 64740 && c.Code == "ABCD-EF23", "lecture de la clé");
            Verifier(Cle.Lire("mvvoix://x:99999/ABCD-EFGH") == null, "port invalide refusé");
            Verifier(Cle.Lire("[\"cle\"] = \"mvvoix://jeu.exemple.fr:64740/K7PQ-2XMA\",") != null, "clé dans un fichier SavedVariables");

            Console.WriteLine("Repère :");
            var pos = Lien.Position(100f, 50f, 10f);
            Verifier(Math.Abs(pos[0] + 50f * Lien.YARD) < 1e-4 && Math.Abs(pos[1] - 10f * Lien.YARD) < 1e-4 && Math.Abs(pos[2] - 100f * Lien.YARD) < 1e-4,
                "WoW (x nord, y ouest, z haut) -> Mumble (X est, Y haut, Z nord), en mètres");
            var d = Lien.Direction(0f);
            Verifier(Math.Abs(d[2] - 1f) < 1e-5 && Math.Abs(d[0]) < 1e-5, "orientation 0 = nord = +Z");
            d = Lien.Direction((float)(Math.PI / 2));
            Verifier(Math.Abs(d[0] + 1f) < 1e-5, "orientation pi/2 = ouest = -X");
            // Mumble : droite = haut × avant. Face au nord, un joueur à l'est (y négatif dans WoW) est à droite.
            var av = Lien.Direction(0f);
            float[] dr = { 1f * av[2] - 0f * av[1], 0f * av[0] - 0f * av[2], 0f * av[1] - 1f * av[0] };
            var est = Lien.Position(0f, -10f, 0f);
            Verifier(est[0] * dr[0] + est[1] * dr[1] + est[2] * dr[2] > 9f, "face au nord, un joueur à l'est s'entend à droite");
            av = Lien.Direction((float)(Math.PI / 2));
            dr = new[] { 1f * av[2] - 0f * av[1], 0f * av[0] - 0f * av[2], 0f * av[1] - 1f * av[0] };
            var nord = Lien.Position(10f, 0f, 0f);
            Verifier(nord[0] * dr[0] + nord[2] * dr[2] > 9f, "face à l'ouest, un joueur au nord s'entend à droite");
            Verifier(Math.Abs(Lien.Angle(6.1f, 0.1f, 0.5f) - 6.2416f) < 1e-3 && Math.Abs(Lien.Angle(1f, 2f, 0.25f) - 1.25f) < 1e-5,
                "orientation interpolée par le plus court chemin");
            Verifier(Math.Abs(MumbleIntegre.DistanceMax(55) - 50.3) < 1e-9 && MumbleIntegre.DistanceMax(3) == 10 && MumbleIntegre.DistanceMax(900) == 100,
                "silence à la distance où le serveur sépare les salons (bornée 10-100 m)");

            Console.WriteLine("MumbleLink :");
            using (var l = new Lien())
            {
                l.Ecrire(new[] { 1.5f, 2.5f, 3.5f }, new[] { 0f, 0f, 1f }, "Élise", "Morrowveil:0:0:0:0");
                l.Ecrire(new[] { 1.5f, 2.5f, 3.5f }, new[] { 0f, 0f, 1f }, "Élise", "Morrowveil:0:0:0:0");
                using (var m = MemoryMappedFile.OpenExisting("MumbleLink"))
                using (var v = m.CreateViewAccessor(0, Lien.TAILLE))
                {
                    Verifier(v.ReadUInt32(0) == 2, "uiVersion = 2");
                    Verifier(v.ReadUInt32(4) == 2, "uiTick incrémenté à chaque écriture");
                    Verifier(v.ReadSingle(8) == 1.5f && v.ReadSingle(16) == 3.5f, "fAvatarPosition");
                    Verifier(v.ReadSingle(556) == 1.5f && v.ReadSingle(576) == 1f, "fCameraPosition / fCameraFront");
                    var nom = new byte[20];
                    v.ReadArray(44, nom, 0, 20);
                    Verifier(Encoding.Unicode.GetString(nom).TrimEnd('\0') == "Morrowveil", "name (wchar_t)");
                    var id = new byte[10];
                    v.ReadArray(592, id, 0, 10);
                    Verifier(Encoding.Unicode.GetString(id) == "Élise", "identity (wchar_t, accents)");
                    Verifier(v.ReadUInt32(1104) == 18, "context_len");
                    var ctx = new byte[18];
                    v.ReadArray(1108, ctx, 0, 18);
                    Verifier(Encoding.UTF8.GetString(ctx) == "Morrowveil:0:0:0:0", "context");
                    var desc = new byte[20];
                    v.ReadArray(1364, desc, 0, 20);
                    Verifier(Encoding.Unicode.GetString(desc) == "Morrowveil", "description");
                    l.Couper();
                    Verifier(v.ReadUInt32(0) == 0, "Couper() remet uiVersion à 0");
                }
            }

            Console.WriteLine("DER et identité :");
            Verifier(BitConverter.ToString(Der.Oid("1.2.840.113549.1.1.11")) == "06-09-2A-86-48-86-F7-0D-01-01-0B", "OID sha256WithRSAEncryption");
            Verifier(BitConverter.ToString(Der.Entier(new byte[] { 0, 0, 0x80 })) == "02-02-00-80", "entier positif (zéro de tête)");
            Verifier(BitConverter.ToString(Der.Entier(3)) == "02-01-03", "petit entier");
            Verifier(Der.Tlv(0x04, new byte[300]).Take(4).SequenceEqual(new byte[] { 0x04, 0x82, 0x01, 0x2C }), "longueur longue");
            // vecteur de test publié pour la dérivation PKCS#12 (mot de passe « smeg », sel 0A58CF64530D823F)
            var kdf = Identite.Kdf(1, Encoding.BigEndianUnicode.GetBytes("smeg\0"), new byte[] { 0x0A, 0x58, 0xCF, 0x64, 0x53, 0x0D, 0x82, 0x3F }, 1, 24);
            Verifier(BitConverter.ToString(kdf).Replace("-", "") == "8AAAE6297B6CB04642AB5B077851284EB7128F1A2A7FBCA3", "dérivation PKCS#12 (vecteur connu)");
            var identite = Convert.FromBase64String(Identite.Nouvelle("Morrowveil"));
            Verifier(identite.Length > 1500 && identite[0] == 0x30, "identité PKCS#12 générée (" + identite.Length + " octets)");

            Console.WriteLine("Profil du Mumble intégré :");
            string dossier = Path.Combine(Path.GetTempPath(), "mv-tests-" + Guid.NewGuid().ToString("N"));
            MumbleIntegre.Racine = dossier;
            Directory.CreateDirectory(Path.Combine(MumbleIntegre.Dossier, "plugins"));
            File.WriteAllText(MumbleIntegre.FichierReglages, "{\"settings_version\":1,\"audio\":{\"input_device\":\"Micro (Realtek)\",\"volume\":1.25},"
                + "\"ui\":{\"hide_in_tray\":false,\"language\":\"fr\"},\"plugins\":{\"x\":{\"path\":\"C:/autre/wow.dll\",\"enabled\":true}}}", new UTF8Encoding(false));
            MumbleIntegre.PreparerReglages("QUJD");
            var racine = new JavaScriptSerializer().DeserializeObject(File.ReadAllText(MumbleIntegre.FichierReglages)) as Dictionary<string, object>;
            var audio = racine["audio"] as Dictionary<string, object>;
            Verifier(audio != null && (string)audio["input_device"] == "Micro (Realtek)", "réglages du joueur conservés (micro)");
            var ui = racine["ui"] as Dictionary<string, object>;
            Verifier((bool)ui["hide_in_tray"] && (string)ui["quit_behavior"] == "AlwaysQuit" && (string)ui["language"] == "fr", "rangé près de l'horloge, quitte sans question");
            Verifier((string)racine["certificate"] == "QUJD" && Convert.ToInt32(racine["settings_version"]) == 1, "identité et version du fichier");
            var misc = (Dictionary<string, object>)racine["misc"];
            Verifier((bool)misc["audio_wizard_has_been_shown"] && (string)audio["transmit_mode"] == "Continuous"
                && Convert.ToDouble(audio["vad_max"]) == 0.65, "1er lancement : pas d'assistant, transmission continue, seuils de voix raisonnables");
            var pa = racine["positional_audio"] as Dictionary<string, object>;
            Verifier(Convert.ToDouble(pa["maximum_distance"]) == MumbleIntegre.DIST_MAX && (bool)pa["transmit_position"]
                && (bool)pa["enable_positional_audio"] && Convert.ToDouble(pa["minimum_volume"]) == 0, "son 3D : distances et transmission");
            Verifier((bool)pa["use_headphone_mode"], "1er lancement : son 3D en mode casque");
            var plugins = racine["plugins"] as Dictionary<string, object>;
            string linkQt = Path.GetFullPath(MumbleIntegre.LinkDll).Replace('\\', '/');
            Verifier(plugins.Count == 2 && plugins.ContainsKey(MumbleIntegre.Sha1(linkQt)), "seul le plugin Link, indexé par SHA-1 du chemin Qt");
            var traits = (Dictionary<string, object>)((Dictionary<string, object>)racine["messages"])["traits"];
            Verifier(traits.Count == 32 && Convert.ToInt32(traits["25"]) == 1 && Convert.ToInt32(traits["19"]) == 0x27, "pas de bulle quand le serveur te déplace");
            // le joueur repasse en détection de la voix avec ses seuils : Mumble l'enregistre en quittant
            File.WriteAllText(MumbleIntegre.FichierReglages, "{\"settings_version\":1,\"audio\":{\"transmit_mode\":\"VAD\",\"vad_min\":0.4,\"vad_max\":0.5},"
                + "\"positional_audio\":{\"use_headphone_mode\":false}}", new UTF8Encoding(false));
            MumbleIntegre.PreparerReglages("QUJD", 40.0);
            racine = new JavaScriptSerializer().DeserializeObject(File.ReadAllText(MumbleIntegre.FichierReglages)) as Dictionary<string, object>;
            audio = racine["audio"] as Dictionary<string, object>;
            Verifier((string)audio["transmit_mode"] == "VAD" && Convert.ToDouble(audio["vad_max"]) == 0.5, "lancements suivants : choix du joueur conservé (mode et seuils)");
            pa = racine["positional_audio"] as Dictionary<string, object>;
            Verifier(!(bool)pa["use_headphone_mode"] && Convert.ToDouble(pa["maximum_distance"]) == 40.0,
                "lancements suivants : enceintes si le joueur l'a choisi ; distance du serveur appliquée");
            Directory.Delete(dossier, true);
            MumbleIntegre.Racine = null;

            Console.WriteLine("Divers :");
            Verifier(MumbleIntegre.Sha1("abc") == "a9993e364706816aba3e25717850c26c9cd0d89d", "SHA-1 hexadécimal minuscule");
            Verifier(MumbleIntegre.Url("1.2.3.4", "64738", "Élise", "a b", "Accueil")
                == "mumble://%C3%89lise:a%20b@1.2.3.4:64738/Accueil?version=1.2.0&title=Morrowveil", "URL mumble:// encodée");
            var faux = new byte[200];
            Encoding.ASCII.GetBytes("MSCF").CopyTo(faux, 50);
            BitConverter.GetBytes(60u).CopyTo(faux, 58);
            faux[74] = 3; faux[75] = 1;
            var cabs = MumbleIntegre.Cabinets(faux);
            Verifier(cabs.Count == 1 && cabs[0][0] == 50 && cabs[0][1] == 60, "repérage d'un cabinet dans un fichier");

            Console.WriteLine(echecs == 0 ? "TOUS LES TESTS PASSENT" : echecs + " ÉCHEC(S)");
            return echecs == 0 ? 0 : 1;
        }

        static int TestInstaller(string racine, string local)
        {
            MumbleIntegre.Racine = racine;
            var t = Stopwatch.StartNew();
            string dernier = null;
            MumbleIntegre.Installer(s =>
            {
                if (s != dernier && (!s.StartsWith("Téléchargement") || s.Contains(" 0 %") || s.Contains("50 %") || s.Contains("100 %")))
                    Console.WriteLine("  " + s);
                dernier = s;
            }, local);
            Console.WriteLine("installé : " + MumbleIntegre.Installe() + " en " + t.Elapsed.TotalSeconds.ToString("0.0") + " s");
            foreach (var f in Directory.GetFiles(MumbleIntegre.Dossier, "*", SearchOption.AllDirectories))
                Console.WriteLine("  " + f.Substring(MumbleIntegre.Dossier.Length + 1) + "  " + new FileInfo(f).Length);
            return MumbleIntegre.Installe() ? 0 : 1;
        }

        static int TestMumble(string racine, string url)
        {
            MumbleIntegre.Racine = racine;
            MumbleIntegre.PreparerReglages(Identite.Nouvelle("Morrowveil"));
            string avant = File.ReadAllText(MumbleIntegre.FichierReglages);
            var p = MumbleIntegre.Lancer(url);
            Console.WriteLine("lancé, pid " + p.Id);
            for (int i = 1; i <= 4; i++)
            {
                Thread.Sleep(2500);
                if (p.HasExited) { Console.WriteLine("Mumble s'est arrêté (code " + p.ExitCode + ")"); return 1; }
                Console.WriteLine("après " + (i * 2.5) + " s :");
                foreach (var f in MumbleIntegre.Fenetres(p.Id).Where(f => f.Visible || f.Titre != ""))
                    Console.WriteLine("    " + f);
            }
            var princ = MumbleIntegre.Principale(p);
            Console.WriteLine("fenêtre principale : " + (princ == null ? "introuvable" : princ.ToString()));
            Console.WriteLine("Montrer (requête focus) : " + MumbleIntegre.Montrer(p));
            Thread.Sleep(1500);
            princ = MumbleIntegre.Principale(p);
            Console.WriteLine("après Montrer : " + (princ == null ? "introuvable" : princ.ToString()));
            Console.WriteLine("processus mumble en cours : " + Process.GetProcessesByName("mumble").Length);
            var t = Stopwatch.StartNew();
            MumbleIntegre.Fermer(p, 8000);
            bool proprement = t.Elapsed.TotalSeconds < 7.5;
            Console.WriteLine("fermé en " + t.Elapsed.TotalSeconds.ToString("0.0") + " s (" + (proprement ? "WM_CLOSE accepté" : "arrêt forcé") + ")");
            string apres = File.ReadAllText(MumbleIntegre.FichierReglages);
            var r = new JavaScriptSerializer { MaxJsonLength = int.MaxValue }.DeserializeObject(apres) as Dictionary<string, object>;
            Console.WriteLine("réglages réécrits par Mumble : " + (apres != avant));
            Console.WriteLine("clés après fermeture : " + string.Join(", ", r.Keys.ToArray()));
            object cert;
            var certAvant = (string)(new JavaScriptSerializer { MaxJsonLength = int.MaxValue }.DeserializeObject(avant) as Dictionary<string, object>)["certificate"];
            if (r.TryGetValue("certificate", out cert))
            {
                File.WriteAllBytes(Path.Combine(racine, "apres.p12"), Convert.FromBase64String((string)cert));
                File.WriteAllBytes(Path.Combine(racine, "avant.p12"), Convert.FromBase64String(certAvant));
                Console.WriteLine("certificat après fermeture : " + ((string)cert == certAvant ? "identique" : "réexporté par Mumble (avant.p12 / apres.p12)"));
            }
            else Console.WriteLine("certificat après fermeture : aucun");
            return 0;
        }

        // L'appli complète, isolée dans <racine> (Mumble déjà préparé là, réglages dans <racine>\appdata)
        static int TestAppli(string racine, int secondes, string cle)
        {
            MumbleIntegre.Racine = racine;
            Application.EnableVisualStyles();
            var appli = new Appli(new[] { cle });
            int n = 0;
            string dernier = null;
            var t = new System.Windows.Forms.Timer { Interval = 1000 };
            t.Tick += (s, e) =>
            {
                string r = appli.Resume().Replace("\r\n", " | ").Trim();
                if (r != dernier) Console.WriteLine("[" + n + " s] " + r);
                dernier = r;
                var m = MumbleIntegre.Trouver();
                if (m != null && n % 5 == 0)
                {
                    foreach (var f in MumbleIntegre.Fenetres(m.Id).Where(f => f.Qt)) Console.WriteLine("      " + f);
                }
                if (m != null) m.Dispose();
                if (++n >= secondes)
                {
                    t.Stop();
                    appli.Quitter();
                    Console.WriteLine("Quitter : processus mumble restants = " + Process.GetProcessesByName("mumble").Length);
                }
            };
            t.Start();
            Application.Run(appli);
            return 0;
        }

        // Fermeture pendant que Mumble est rangé près de l'horloge (cas de « Quitter » dans l'appli)
        static int TestFermerCache(string racine, string url)
        {
            MumbleIntegre.Racine = racine;
            MumbleIntegre.PreparerReglages(Identite.Nouvelle("Morrowveil"));
            var p = MumbleIntegre.Lancer(url);
            Thread.Sleep(6000);
            foreach (var f in MumbleIntegre.Fenetres(p.Id).Where(f => f.Qt)) Console.WriteLine("    " + f);
            var princ = MumbleIntegre.Principale(p);
            Console.WriteLine("avant fermeture : " + (princ == null ? "introuvable" : princ.ToString()) + ", question à l'écran : " + MumbleIntegre.Question(p));
            var t = Stopwatch.StartNew();
            MumbleIntegre.Fermer(p, 8000);
            Console.WriteLine("fermé en " + t.Elapsed.TotalSeconds.ToString("0.0") + " s (" + (t.Elapsed.TotalSeconds < 7.5 ? "WM_CLOSE accepté" : "arrêt forcé") + ")");
            Console.WriteLine("processus mumble restants : " + Process.GetProcessesByName("mumble").Length);
            var r = new JavaScriptSerializer { MaxJsonLength = int.MaxValue }.DeserializeObject(File.ReadAllText(MumbleIntegre.FichierReglages)) as Dictionary<string, object>;
            object v;
            if (r.TryGetValue("audio", out v)) Console.WriteLine("audio enregistré par Mumble : " + string.Join(", ", ((Dictionary<string, object>)v).Select(kv => kv.Key + "=" + kv.Value).ToArray()));
            if (r.TryGetValue("misc", out v)) Console.WriteLine("misc enregistré par Mumble : " + string.Join(", ", ((Dictionary<string, object>)v).Where(kv => kv.Key != "database_location").Select(kv => kv.Key + "=" + kv.Value).ToArray()));
            return 0;
        }

        static int TestPasserelle(string texteCle, int secondes)
        {
            var c = Cle.Lire(texteCle);
            if (c == null) { Console.WriteLine("clé invalide"); return 2; }
            var recu = new List<string>();
            var p = new Passerelle(l => { lock (recu) recu.Add(string.Join("|", l)); });
            p.Demarrer(c);
            Thread.Sleep(1500);
            p.Envoyer("ETAT\t1\t1");
            Thread.Sleep(secondes * 1000);
            p.Arreter();
            lock (recu) foreach (var l in recu) Console.WriteLine(l);
            return 0;
        }

        // Son 3D avec le vrai Mumble : clés du profil acceptées (une clé inconnue disparaît quand Mumble
        // réenregistre), plugin Link lié. Avec outils/faux_mumble.py en face, on voit le contexte envoyé et
        // la position jointe à chaque paquet de voix. La question du certificat reçoit « Oui » par UI Automation.
        static int TestSon3D(string racine, string url)
        {
            MumbleIntegre.Racine = racine;
            MumbleIntegre.PreparerReglages(Identite.Nouvelle("Morrowveil"));
            var js = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
            var r = js.DeserializeObject(File.ReadAllText(MumbleIntegre.FichierReglages)) as Dictionary<string, object>;
            var pa = (Dictionary<string, object>)r["positional_audio"];
            MumbleIntegre.Sous(r, "network")["restrict_to_tcp"] = true;   // test : la voix passe par TLS, lisible par le faux serveur
            pa["cle_bidon_morrowveil"] = true;   // témoin : une clé inconnue doit disparaître
            File.WriteAllText(MumbleIntegre.FichierReglages, js.Serialize(r), new UTF8Encoding(false));
            Console.WriteLine("positional_audio écrit : " + string.Join(", ", pa.Select(kv => kv.Key + "=" + kv.Value).ToArray()));
            using (var l = new Lien())
            {
                var p = MumbleIntegre.Lancer(url);
                for (int i = 0; i < 400; i++)
                {
                    l.Ecrire(Lien.Position(100f + i * 0.05f, 50f, 10f), Lien.Direction(0.5f), "Test", "Morrowveil:571:0:0:0");
                    Thread.Sleep(50);
                    if (i % 20 == 0) foreach (var q in MumbleIntegre.Fenetres(p.Id).Where(f => f.Qt && f.Dialogue && f.Visible))
                    {
                        // question du certificat : on clique « Oui » comme le ferait le joueur
                        var el = System.Windows.Automation.AutomationElement.FromHandle(q.H);
                        foreach (System.Windows.Automation.AutomationElement bt in el.FindAll(System.Windows.Automation.TreeScope.Descendants,
                            new System.Windows.Automation.PropertyCondition(System.Windows.Automation.AutomationElement.ControlTypeProperty, System.Windows.Automation.ControlType.Button)))
                        {
                            if (bt.Current.Name != "Oui" && bt.Current.Name != "&Oui" && bt.Current.Name != "Yes") continue;
                            Console.WriteLine("question « " + q.Titre + " » : clic sur " + bt.Current.Name);
                            ((System.Windows.Automation.InvokePattern)bt.GetCurrentPattern(System.Windows.Automation.InvokePattern.Pattern)).Invoke();
                        }
                    }
                }
                MumbleIntegre.Fermer(p, 8000);
            }
            r = js.DeserializeObject(File.ReadAllText(MumbleIntegre.FichierReglages)) as Dictionary<string, object>;
            object v;
            Console.WriteLine("positional_audio réenregistré par Mumble : " + (r.TryGetValue("positional_audio", out v)
                ? string.Join(", ", ((Dictionary<string, object>)v).Select(kv => kv.Key + "=" + kv.Value).ToArray()) : "(aucun)"));
            return 0;
        }

        // Écrit une position fixe dans MumbleLink pendant 30 s (pour voir « Link » s'activer dans Mumble)
        static int LienContinu()
        {
            using (var l = new Lien())
            {
                for (int i = 0; i < 600; i++)
                {
                    l.Ecrire(Lien.Position(i * 0.1f, 0, 0), Lien.Direction(0), "Test", "Morrowveil:test");
                    Thread.Sleep(50);
                }
            }
            return 0;
        }
    }
#endif
}
