// =============================================================================
//  Morrowveil Voix : appli compagnon Windows (.NET Framework 4, C# 5)
//
//  - lit la clé mvvoix://hôte:port/CODE (presse-papiers, SavedVariables de l'addon,
//    ou saisie), se connecte à la passerelle du serveur ;
//  - configure Mumble pour le son 3D (audio positionnel + plugin « Link ») ;
//  - lance Mumble connecté au serveur, sous le nom du personnage en jeu ;
//  - écrit la position du personnage dans la mémoire partagée « MumbleLink »
//    (20 fois par seconde, interpolée) : Mumble fait le son 3D tout seul.
//
//  Compilation : compiler.bat (utilise le compilateur C# fourni avec Windows).
// =============================================================================
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Globalization;
using System.IO;
using System.IO.MemoryMappedFiles;
using System.Linq;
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
[assembly: AssemblyDescription("Voix de proximité du serveur Morrowveil : son 3D dans Mumble")]
[assembly: AssemblyProduct("Morrowveil")]
[assembly: AssemblyVersion("1.0.0.0")]
[assembly: AssemblyFileVersion("1.0.0.0")]

namespace MorrowveilVoix
{
    static class Program
    {
        public const string VERSION = "1.0.0";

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
    // -------------------------------------------------------------------------
    static class Reglages
    {
        static string Dossier
        {
            get { return Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "MorrowveilVoix"); }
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

        static string CheminProcessus(Process p)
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
                catch (System.ComponentModel.Win32Exception) { }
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
    //  Mumble : emplacement, réglages (son 3D), lancement
    // -------------------------------------------------------------------------
    static class MumbleCfg
    {
        public const double DIST_MIN = 2.0, DIST_MAX = 35.0;   // mètres (le serveur regroupe à 40 yards)

        public static string Exe()
        {
            try
            {
                using (var k = Registry.ClassesRoot.OpenSubKey(@"mumble\shell\open\command"))
                {
                    string exe = CheminDeCommande(k == null ? null : k.GetValue("") as string);
                    if (exe != null && File.Exists(exe)) return exe;
                }
            }
            catch (System.Security.SecurityException) { }
            foreach (var racine in new[] { Environment.GetEnvironmentVariable("ProgramW6432"),
                                           Environment.GetEnvironmentVariable("ProgramFiles"),
                                           Environment.GetEnvironmentVariable("ProgramFiles(x86)") })
            {
                if (string.IsNullOrEmpty(racine)) continue;
                foreach (var rel in new[] { @"Mumble\client\mumble.exe", @"Mumble\mumble.exe" })
                {
                    string p = Path.Combine(racine, rel);
                    if (File.Exists(p)) return p;
                }
            }
            return null;
        }

        public static string CheminDeCommande(string cmd)
        {
            if (string.IsNullOrEmpty(cmd)) return null;
            cmd = cmd.Trim();
            if (cmd.StartsWith("\""))
            {
                int fin = cmd.IndexOf('"', 1);
                return fin > 1 ? cmd.Substring(1, fin - 1) : null;
            }
            int i = cmd.IndexOf(".exe", StringComparison.OrdinalIgnoreCase);
            return i > 0 ? cmd.Substring(0, i + 4) : null;
        }

        public static bool EnCours()
        {
            var l = Process.GetProcessesByName("mumble");
            foreach (var p in l) p.Dispose();
            return l.Length > 0;
        }

        public static string Reglages(string exe)
        {
            var local = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
            var roaming = Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData);
            var candidats = new List<string>();
            if (exe != null) candidats.Add(Path.Combine(Path.GetDirectoryName(exe), "mumble_settings.json"));
            candidats.Add(Path.Combine(local, "Mumble", "Mumble", "mumble_settings.json"));
            candidats.Add(Path.Combine(roaming, "Mumble", "Mumble", "mumble_settings.json"));
            candidats.Add(Path.Combine(local, "Mumble", "mumble_settings.json"));
            candidats.Add(Path.Combine(roaming, "Mumble", "mumble_settings.json"));
            return candidats.FirstOrDefault(File.Exists);
        }

        public static List<string> LinkDlls(string exe)
        {
            var res = new List<string>();
            if (exe == null) return res;
            string dossier = Path.Combine(Path.GetDirectoryName(exe), "plugins");
            if (!Directory.Exists(dossier)) return res;
            foreach (var f in Directory.GetFiles(dossier, "*.dll"))
                if (string.Equals(Path.GetFileName(f), "link.dll", StringComparison.OrdinalIgnoreCase)) res.Add(Path.GetFullPath(f));
            return res;
        }

        static bool EstLink(string chemin)
        {
            return chemin != null && chemin.Replace('\\', '/').EndsWith("/link.dll", StringComparison.OrdinalIgnoreCase);
        }

        public static string Sha1(string s)
        {
            using (var h = SHA1.Create())
                return string.Concat(h.ComputeHash(Encoding.UTF8.GetBytes(s)).Select(b => b.ToString("x2")).ToArray());
        }

        static JavaScriptSerializer Json()
        {
            return new JavaScriptSerializer { MaxJsonLength = int.MaxValue, RecursionLimit = 512 };
        }

        static Dictionary<string, object> Sous(Dictionary<string, object> d, string cle)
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

        static bool Vrai(Dictionary<string, object> d, string cle)
        {
            object v;
            return d != null && d.TryGetValue(cle, out v) && v is bool && (bool)v;
        }

        public static bool EstConfigure(string fichier)
        {
            try
            {
                var racine = Json().DeserializeObject(File.ReadAllText(fichier, Encoding.UTF8)) as Dictionary<string, object>;
                if (racine == null) return false;
                object v;
                var pa = racine.TryGetValue("positional_audio", out v) ? v as Dictionary<string, object> : null;
                if (!Vrai(pa, "enable_positional_audio") || !Vrai(pa, "transmit_position")) return false;
                var plugins = racine.TryGetValue("plugins", out v) ? v as Dictionary<string, object> : null;
                if (plugins == null) return false;
                foreach (var e in plugins.Values.OfType<Dictionary<string, object>>())
                {
                    object chemin;
                    if (e.TryGetValue("path", out chemin) && EstLink(chemin as string) && Vrai(e, "enabled") && Vrai(e, "positional_data_enabled"))
                        return true;
                }
                return false;
            }
            catch (Exception) { return false; }
        }

        // Active l'audio positionnel et le plugin Link (Mumble doit être fermé : il réécrit ce fichier en quittant)
        public static void Configurer(string fichier, string exe)
        {
            string texte = File.ReadAllText(fichier, Encoding.UTF8);
            var racine = Json().DeserializeObject(texte) as Dictionary<string, object>;
            if (racine == null) throw new InvalidDataException("mumble_settings.json illisible");
            string sauvegarde = fichier + ".avant-morrowveil";
            if (!File.Exists(sauvegarde)) File.Copy(fichier, sauvegarde);

            var pa = Sous(racine, "positional_audio");
            pa["enable_positional_audio"] = true;
            pa["transmit_position"] = true;
            pa["minimum_distance"] = DIST_MIN;
            pa["maximum_distance"] = DIST_MAX;
            pa["minimum_volume"] = 0.0;
            if (!pa.ContainsKey("bloom")) pa["bloom"] = 0.5;

            var plugins = Sous(racine, "plugins");
            foreach (var e in plugins.Values.OfType<Dictionary<string, object>>())
            {
                object chemin;
                if (e.TryGetValue("path", out chemin) && EstLink(chemin as string))
                {
                    e["enabled"] = true;
                    e["positional_data_enabled"] = true;
                }
            }
            foreach (var dll in LinkDlls(exe))
            {
                // Mumble indexe ses plugins par SHA-1 du chemin (séparateurs « / » de Qt) ; les entrées
                // qui ne correspondent à aucun plugin sont ignorées, on écrit donc les deux formes.
                foreach (var variante in new[] { dll.Replace('\\', '/'), dll.Replace('/', '\\') })
                {
                    string cle = Sha1(variante);
                    object v;
                    var e = plugins.TryGetValue(cle, out v) ? v as Dictionary<string, object> : null;
                    if (e == null)
                    {
                        e = new Dictionary<string, object> { { "path", variante }, { "keyboard_monitoring_allowed", false } };
                        plugins[cle] = e;
                    }
                    e["enabled"] = true;
                    e["positional_data_enabled"] = true;
                }
            }
            string tmp = fichier + ".tmp";
            File.WriteAllText(tmp, Json().Serialize(racine), new UTF8Encoding(false));
            File.Copy(tmp, fichier, true);
            File.Delete(tmp);
        }

        public static string Url(string hote, string port, string nom, string mdp, string salon)
        {
            return string.Format("mumble://{0}:{1}@{2}:{3}/{4}?version=1.2.0&title=Morrowveil",
                Uri.EscapeDataString(nom), Uri.EscapeDataString(mdp ?? ""), hote, port, Uri.EscapeDataString(salon ?? ""));
        }

        public static void Lancer(string exe, string url)
        {
            if (exe != null)
                Process.Start(new ProcessStartInfo(exe, "\"" + url + "\"") { UseShellExecute = false });
            else
                Process.Start(url);   // gestionnaire d'URL mumble:// de Windows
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
        float orientation;
        string contexte = "";
        DateTime tCible;
        bool lienSignale;

        // Mumble
        string exe, fichierReglages;
        bool mumbleEnCours, mumbleConfigure;
        bool attenteFermeture, fermeParJoueur, conseilDonne;
        DateTime dernierLancement = DateTime.MinValue;
        string dernierNom;
        DateTime dernierPing = DateTime.Now;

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
            menu.Items.Add("Ouvrir Mumble (connexion)", null, (s, e) => LancerMumble(true));
            menu.Items.Add("Configurer Mumble (son 3D)", null, (s, e) => ConfigurerMaintenant(true));
            miAuto = new ToolStripMenuItem("Connecter Mumble automatiquement") { Checked = auto, CheckOnClick = true };
            miAuto.CheckedChanged += (s, e) => DefinirAuto(miAuto.Checked);
            menu.Items.Add(miAuto);
            menu.Items.Add("Télécharger Mumble", null, (s, e) => Ouvrir("https://www.mumble.info/downloads/"));
            menu.Items.Add(new ToolStripSeparator());
            menu.Items.Add("Quitter", null, (s, e) => Quitter());

            icone = new NotifyIcon { Icon = Dessin.Icone(), Text = "Morrowveil Voix", Visible = true, ContextMenuStrip = menu };
            icone.DoubleClick += (s, e) => Montrer();

            passerelle = new Passerelle(p => { try { fenetre.BeginInvoke(new Action(() => Recevoir(p))); } catch (InvalidOperationException) { } });

            rapide = new System.Windows.Forms.Timer { Interval = 50 };
            rapide.Tick += (s, e) => EcrireLien();
            rapide.Start();
            lent = new System.Windows.Forms.Timer { Interval = 1000 };
            lent.Tick += (s, e) => Surveiller();
            lent.Start();

            if (cle == null) cle = Recherche.PressePapiers() ?? Recherche.SavedVariables();
            if (cle != null)
            {
                Enregistrer(cle);
                passerelle.Demarrer(cle);
                Bulle("Morrowveil Voix est lancé. Je connecte Mumble dès que ton personnage est en jeu.");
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

        static void Ouvrir(string url)
        {
            try { Process.Start(url); }
            catch (Exception) { }
        }

        void Deconnecte()
        {
            connecte = false;
            enJeu = false;
            nomPerso = null;
            etatVoix = salonVoix = "";
            cible = depart = rendu = null;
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
                case "HORS":
                    enJeu = false;
                    cible = depart = rendu = null;
                    etatVoix = salonVoix = "";
                    break;
                case "VOIX":
                    etatVoix = p.Length > 1 ? p[1] : "";
                    salonVoix = p.Length > 2 ? p[2] : "";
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
            orientation = o;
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
                    lien.Ecrire(rendu, Lien.Direction(orientation), nomPerso, contexte);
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
            bool actif = lien.Actif && mumbleEnCours;
            if (actif != lienSignale || (DateTime.Now - dernierPing).TotalSeconds >= 20)
            {
                lienSignale = actif;
                dernierPing = DateTime.Now;
                passerelle.Envoyer("ETAT\t" + (mumbleEnCours ? "1" : "0") + "\t" + (actif ? "1" : "0"));
                passerelle.Envoyer("PING");
            }
        }

        // --- surveillance de Mumble : 1 fois par seconde ---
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
            exe = MumbleCfg.Exe();
            bool avant = mumbleEnCours;
            mumbleEnCours = MumbleCfg.EnCours();
            fichierReglages = MumbleCfg.Reglages(exe);
            mumbleConfigure = fichierReglages != null && MumbleCfg.EstConfigure(fichierReglages);

            if (avant && !mumbleEnCours)
            {
                if (attenteFermeture)
                {
                    attenteFermeture = false;
                    if (ConfigurerMaintenant(false) && enJeu) LancerMumble(true);
                }
                else if (enJeu)
                {
                    fermeParJoueur = true;
                    Bulle("Mumble fermé : je ne le relance pas. Clic droit sur mon icône > Ouvrir Mumble pour revenir.");
                }
            }

            if (exe != null && !mumbleConfigure)
            {
                if (!mumbleEnCours && fichierReglages != null)
                {
                    ConfigurerMaintenant(false);
                }
                else if (mumbleEnCours && !attenteFermeture)
                {
                    attenteFermeture = true;
                    if (!conseilDonne)
                    {
                        conseilDonne = true;
                        Bulle("Pour le son 3D, quitte Mumble une fois (clic droit sur son icône > Quitter) : je le configure et je le relance.");
                    }
                }
            }

            if (auto && enJeu && hoteMumble != null && etatVoix == "absent" && !fermeParJoueur && !attenteFermeture
                && (nomPerso != dernierNom || (DateTime.Now - dernierLancement).TotalSeconds > 45))
            {
                LancerMumble(false);
            }
            fenetre.Rafraichir();
            MajIcone();
        }

        public bool ConfigurerMaintenant(bool demandeJoueur)
        {
            if (exe == null)
            {
                if (demandeJoueur) Bulle("Mumble n'est pas installé : menu > Télécharger Mumble.");
                return false;
            }
            if (MumbleCfg.EnCours())
            {
                if (demandeJoueur)
                {
                    attenteFermeture = true;
                    Bulle("Quitte Mumble (clic droit sur son icône > Quitter) : je le configure et je le relance.");
                }
                return false;
            }
            string f = MumbleCfg.Reglages(exe);
            if (f == null)
            {
                if (demandeJoueur) Bulle("Lance Mumble une première fois (assistant audio), puis quitte-le : je le configurerai.");
                return false;
            }
            try
            {
                MumbleCfg.Configurer(f, exe);
                mumbleConfigure = MumbleCfg.EstConfigure(f);
                if (mumbleConfigure) Bulle("Mumble est configuré pour le son 3D.");
                return mumbleConfigure;
            }
            catch (Exception e)
            {
                erreur = "Configuration de Mumble impossible : " + e.Message;
                return false;
            }
        }

        public void LancerMumble(bool demandeJoueur)
        {
            if (hoteMumble == null || nomPerso == null)
            {
                if (demandeJoueur) Bulle("Connecte d'abord ton personnage en jeu (voix activée).");
                return;
            }
            if (exe == null)
            {
                Bulle("Mumble n'est pas installé : menu > Télécharger Mumble, puis relance-moi.");
                return;
            }
            dernierLancement = DateTime.Now;
            dernierNom = nomPerso;
            if (demandeJoueur) fermeParJoueur = false;
            try
            {
                MumbleCfg.Lancer(exe, MumbleCfg.Url(hoteMumble, portMumble, nomPerso, mdpMumble, salonAccueil));
            }
            catch (Exception e)
            {
                erreur = "Lancement de Mumble impossible : " + e.Message;
            }
        }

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
            if (exe == null) sb.AppendLine("Mumble : non installé (menu > Télécharger Mumble).");
            else
            {
                sb.AppendLine("Mumble : " + (mumbleEnCours ? "lancé" : "fermé") + ", son 3D " + (mumbleConfigure ? "configuré" :
                    attenteFermeture ? "à configurer : quitte Mumble une fois" : "pas encore configuré"));
            }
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
            string t = !connecte ? "déconnecté" : !enJeu ? "hors jeu" : TexteEtat();
            string texte = "Morrowveil Voix : " + t;
            icone.Text = texte.Length > 63 ? texte.Substring(0, 63) : texte;
            miEtat.Text = texte;
        }

        void Quitter()
        {
            rapide.Stop();
            lent.Stop();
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
            var bMumble = new Button { Text = "Ouvrir Mumble", Location = new Point(16, 262), Width = 130 };
            bMumble.Click += (s, e) => appli.LancerMumble(true);
            var bConfig = new Button { Text = "Configurer le son 3D", Location = new Point(154, 262), Width = 150 };
            bConfig.Click += (s, e) => appli.ConfigurerMaintenant(true);
            var bMasquer = new Button { Text = "Masquer", Location = new Point(414, 262), Width = 90 };
            bMasquer.Click += (s, e) => Hide();
            Controls.AddRange(new Control[] { titre, aide, champCle, bCle, etat, caseAuto, bMumble, bConfig, bMasquer });
        }

        public void Rafraichir()
        {
            if (!IsHandleCreated) return;
            etat.Text = appli.Resume();
            caseAuto.Checked = appli.Auto;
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

            Console.WriteLine("Réglages Mumble :");
            string dossier = Path.Combine(Path.GetTempPath(), "mv-tests-" + Guid.NewGuid().ToString("N"));
            Directory.CreateDirectory(Path.Combine(dossier, "client", "plugins"));
            string exe = Path.Combine(dossier, "client", "mumble.exe");
            File.WriteAllText(exe, "");
            File.WriteAllText(Path.Combine(dossier, "client", "plugins", "link.dll"), "");
            string fichier = Path.Combine(dossier, "mumble_settings.json");
            string linkQt = Path.Combine(dossier, "client", "plugins", "link.dll").Replace('\\', '/');
            File.WriteAllText(fichier, "{\n    \"audio\": {\n        \"input_device\": \"Micro (Realtek)\",\n        \"volume\": 1.25\n    },\n"
                + "    \"certificate\": \"MIIKSQIBAzCCCg8GCSqGSIb3DQEHAaCCCgAEggn8\",\n"
                + "    \"plugins\": {\n        \"" + MumbleCfg.Sha1("C:/autre/plugins/gtav.dll") + "\": {\n            \"path\": \"C:/autre/plugins/gtav.dll\",\n"
                + "            \"enabled\": true,\n            \"positional_data_enabled\": false,\n            \"keyboard_monitoring_allowed\": false\n        }\n    }\n}\n",
                new UTF8Encoding(false));
            Verifier(!MumbleCfg.EstConfigure(fichier), "fichier d'origine : son 3D non configuré");
            MumbleCfg.Configurer(fichier, exe);
            Verifier(MumbleCfg.EstConfigure(fichier), "après Configurer : son 3D configuré");
            var racine = new JavaScriptSerializer().DeserializeObject(File.ReadAllText(fichier)) as Dictionary<string, object>;
            var audio = racine["audio"] as Dictionary<string, object>;
            Verifier(audio != null && (string)audio["input_device"] == "Micro (Realtek)" && Convert.ToDouble(audio["volume"]) == 1.25,
                "autres réglages conservés");
            Verifier((string)racine["certificate"] == "MIIKSQIBAzCCCg8GCSqGSIb3DQEHAaCCCgAEggn8", "certificat conservé");
            var pa = racine["positional_audio"] as Dictionary<string, object>;
            Verifier(Convert.ToDouble(pa["maximum_distance"]) == MumbleCfg.DIST_MAX && (bool)pa["transmit_position"], "distances et transmission");
            var plugins = racine["plugins"] as Dictionary<string, object>;
            Verifier(plugins.ContainsKey(MumbleCfg.Sha1(linkQt)), "entrée Link indexée par SHA-1 du chemin Qt (" + MumbleCfg.Sha1(linkQt).Substring(0, 8) + "...)");
            var gta = plugins[MumbleCfg.Sha1("C:/autre/plugins/gtav.dll")] as Dictionary<string, object>;
            Verifier(gta != null && !(bool)gta["positional_data_enabled"], "les autres plugins ne sont pas touchés");
            Verifier(File.Exists(fichier + ".avant-morrowveil"), "sauvegarde du fichier d'origine");
            Verifier(MumbleCfg.Sha1("abc") == "a9993e364706816aba3e25717850c26c9cd0d89d", "SHA-1 hexadécimal minuscule");
            Verifier(MumbleCfg.Url("1.2.3.4", "64738", "Élise", "a b", "Accueil")
                == "mumble://%C3%89lise:a%20b@1.2.3.4:64738/Accueil?version=1.2.0&title=Morrowveil", "URL mumble:// encodée");
            Verifier(MumbleCfg.CheminDeCommande("\"C:\\Program Files\\Mumble\\client\\mumble.exe\" \"%1\"")
                == "C:\\Program Files\\Mumble\\client\\mumble.exe", "chemin de mumble.exe depuis le registre");
            Directory.Delete(dossier, true);

            Console.WriteLine(echecs == 0 ? "TOUS LES TESTS PASSENT" : echecs + " ÉCHEC(S)");
            return echecs == 0 ? 0 : 1;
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
