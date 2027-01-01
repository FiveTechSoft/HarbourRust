//! Android TLogin preview build driver. Not a general PRG backend.
use std::{env, fs, path::{Path, PathBuf}, process::Command};
type Result<T> = std::result::Result<T, String>;
fn run(exe: &Path, args: &[&str], root: &Path, java: &Path) -> Result<()> {
    println!("[Android] {}", exe.display());
    let status = Command::new(exe).args(args).current_dir(root).env("JAVA_HOME", java)
        .status().map_err(|e| format!("{}: {e}", exe.display()))?;
    if status.success() { Ok(()) } else { Err(format!("{}: {status}", exe.display())) }
}
fn s(p: &Path) -> Result<&str> { p.to_str().ok_or_else(|| "Non UTF-8 path".into()) }
fn root() -> Result<PathBuf> {
    let cwd = env::current_dir().map_err(|e| e.to_string())?;
    let exe = env::current_exe().map_err(|e| e.to_string())?;
    cwd.ancestors().chain(exe.ancestors()).find(|p| p.join("tools/android-login.py").is_file() && p.join("gui/android/AndroidManifest.xml").is_file()).map(Path::to_path_buf).ok_or_else(|| "Android preview sources not found; apply V0030 and V0031".into())
}
pub fn dispatch(args: &[String]) -> Option<Result<()>> {
    if !args.windows(2).any(|w| w[0] == "--target" && w[1] == "android") { return None; }
    Some(build(args))
}
fn build(args: &[String]) -> Result<()> {
    let mut pos = Vec::new(); let mut install = false; let mut device = None; let mut i = 0;
    while i < args.len() { match args[i].as_str() {
        "--target" if args.get(i+1).map(String::as_str)==Some("android") => i+=1,
        "--run" => install=true,
        "--device" => { i+=1; device=Some(args.get(i).ok_or("Missing device serial")?.as_str()); },
        x if x.starts_with('-') => return Err(format!("Unsupported Android option: {x}")),
        x => pos.push(x),
    } i+=1; }
    if pos.len()!=2 || !pos[0].to_ascii_lowercase().ends_with(".prg") || !pos[1].to_ascii_lowercase().ends_with(".apk") { return Err("Usage: hbc input.prg output.apk --target android [--run] [--device SERIAL]".into()); }
    let cwd=env::current_dir().map_err(|e|e.to_string())?;
    let input=cwd.join(pos[0]); let output=cwd.join(pos[1]); let root=root()?;
    if !input.is_file() { return Err(format!("PRG not found: {}",input.display())); }
    let sdk=env::var_os("ANDROID_HOME").or_else(||env::var_os("ANDROID_SDK_ROOT")).map(PathBuf::from).or_else(||env::var_os("LOCALAPPDATA").map(|p|PathBuf::from(p).join("Android/Sdk"))).ok_or("Set ANDROID_HOME")?;
    let java=env::var_os("JAVA_HOME").map(PathBuf::from).unwrap_or_else(||PathBuf::from(r"C:\Program Files\Android\Android Studio\jbr"));
    let bin=|name:&str| java.join("bin").join(if cfg!(windows){format!("{name}.exe")}else{name.into()});
    let bt=sdk.join("build-tools/36.1.0"); let jar=sdk.join("platforms/android-36/android.jar");
    let tool=|name:&str| bt.join(if cfg!(windows){format!("{name}.exe")}else{name.into()});
    let d8=bt.join("lib/d8.jar"); let signer=bt.join("lib/apksigner.jar");
    let adb=sdk.join("platform-tools").join(if cfg!(windows){"adb.exe"}else{"adb"});
    for p in [bin("java"),bin("javac"),bin("jar"),bin("keytool"),tool("aapt2"),tool("zipalign"),jar.clone(),d8.clone(),signer.clone()] { if !p.is_file(){return Err(format!("Missing tool: {}",p.display()));} }
    if install && !adb.is_file(){return Err(format!("Missing ADB: {}",adb.display()));}
    let base=root.join("target/android-login"); fs::create_dir_all(&base).map_err(|e|e.to_string())?;
    let work=base.join(format!("build-{}",std::process::id())); fs::create_dir(&work).map_err(|e|e.to_string())?;
    let result=(|| {
        let src=work.join("src"); let classes=work.join("classes"); let dex=work.join("dex");
        for p in [&src,&classes,&dex] {fs::create_dir(p).map_err(|e|e.to_string())?;}
        let cj=work.join("classes.jar"); let unsigned=work.join("unsigned.apk"); let aligned=work.join("aligned.apk"); let signed=work.join("signed.apk"); let key=base.join("debug.keystore");
        let exec=|exe:&Path,a:&[&str]|run(exe,a,&root,&java);
        exec(Path::new(if cfg!(windows){"python"}else{"python3"}), &["tools/android-login.py",s(&input)?,s(&src)?])?;
        exec(&bin("javac"), &["-encoding","UTF-8","-source","8","-target","8","-classpath",s(&jar)?,"-d",s(&classes)?,s(&src.join("TLogin.java"))?,s(&src.join("LoginConfig.java"))?])?;
        exec(&bin("jar"), &["cf",s(&cj)?,"-C",s(&classes)?,"."])?;
        exec(&bin("java"), &["-cp",s(&d8)?,"com.android.tools.r8.D8","--min-api","24","--lib",s(&jar)?,"--output",s(&dex)?,s(&cj)?])?;
        exec(&tool("aapt2"), &["link","-I",s(&jar)?,"--manifest",s(&root.join("gui/android/AndroidManifest.xml"))?,"-o",s(&unsigned)?])?;
        exec(&bin("jar"), &["uf",s(&unsigned)?,"-C",s(&dex)?,"classes.dex"])?;
        exec(&tool("zipalign"), &["-f","4",s(&unsigned)?,s(&aligned)?])?;
        if !key.exists(){exec(&bin("keytool"), &["-genkeypair","-keystore",s(&key)?,"-storepass","android","-keypass","android","-alias","androiddebugkey","-dname","CN=Android Debug","-keyalg","RSA","-keysize","2048","-validity","10000"])?;}
        exec(&bin("java"), &["-jar",s(&signer)?,"sign","--ks",s(&key)?,"--ks-pass","pass:android","--key-pass","pass:android","--out",s(&signed)?,s(&aligned)?])?;
        exec(&bin("java"), &["-jar",s(&signer)?,"verify",s(&signed)?])?;
        fs::copy(&signed,&output).map_err(|e|e.to_string())?;
        println!("APK: {}",output.display());
        if install { let mut a=Vec::new(); if let Some(d)=device {a.extend(["-s",d]);} let mut b=a.clone(); b.extend(["get-state"]); exec(&adb,&b)?; let mut b=a.clone(); b.extend(["install","-r",s(&output)?]); exec(&adb,&b)?; a.extend(["shell","am","start","-W","-n","org.harbourrust.login/.TLogin"]); exec(&adb,&a)?; }
        Ok(())
    })();
    if result.is_ok(){let _=fs::remove_dir_all(&work);}else{eprintln!("Build files retained: {}",work.display());}
    result
}
