; Windows installer for Makara (Inno Setup 6), unsigned. Makara ships on its own, not in the CDMC_master_system_installer.
; Built on the Windows CI runner after the Release VST3 build by installer\windows\build.ps1:
;   ISCC.exe /DAppVer=<version> installer\windows\installer.iss  ->  Makara-v<version>-Windows-installer.exe
; Installs Makara.vst3 to C:\Program Files\Common Files\VST3 and the guides to
; C:\Program Files\Castle Danger Music Company\Guides (the same Guides folder the Mix System installer uses).
#ifndef AppVer
  #error Pass the version: ISCC.exe /DAppVer=1.2.3 installer\windows\installer.iss
#endif
#define Name "Makara"
#define Bundle "Makara.vst3"
#define Art "build\Makara_artefacts\Release"

[Setup]
AppId={{2C19D031-3C54-40F4-B163-ADB8DA2F8CE9}
AppName=Castle Danger Music Company {#Name}
AppVersion={#AppVer}
AppVerName=Castle Danger Music Company {#Name} {#AppVer}
AppPublisher=Castle Danger Music Company
AppPublisherURL=https://castledangermusic.com
VersionInfoVersion={#AppVer}
SourceDir=..\..
OutputDir=build-installer-win
OutputBaseFilename=Makara-v{#AppVer}-Windows-installer
DefaultDirName={autopf}\Castle Danger Music Company
DisableDirPage=yes
DefaultGroupName=Castle Danger Music Company
DisableProgramGroupPage=yes
DisableWelcomePage=no
UninstallFilesDir={app}\Uninstall\{#Name}
UninstallDisplayName=Castle Danger Music Company {#Name}
LicenseFile=LICENSE.txt
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
WizardStyle=modern
Compression=lzma2/max
SolidCompression=yes

[Messages]
WelcomeLabel2=This installs {#Name} {#AppVer}, the drum polish effect, as a 64-bit VST3 plug-in.%n%nThe plug-in goes to C:\Program Files\Common Files\VST3, the guides to C:\Program Files\Castle Danger Music Company\Guides.%n%nClose your DAW before you continue, then start it again afterwards so it finds {#Name}.

[InstallDelete]
; an older copy, from this installer or copied by hand from the zip, so the DAW doesn't see two versions
Type: filesandordirs; Name: "{commoncf64}\VST3\{#Bundle}"
Type: filesandordirs; Name: "{commoncf64}\VST3\Castle Danger\{#Bundle}"

[Files]
Source: "{#Art}\VST3\{#Bundle}\*"; DestDir: "{commoncf64}\VST3\{#Bundle}"; Flags: recursesubdirs createallsubdirs ignoreversion
Source: "controls.txt"; DestDir: "{app}\Guides"; DestName: "{#Name} - controls.txt"; Flags: ignoreversion
Source: "THIRD-PARTY-NOTICES.txt"; DestDir: "{app}\Guides"; DestName: "{#Name} - third-party notices.txt"; Flags: ignoreversion

[Icons]
Name: "{group}\{#Name} - controls"; Filename: "{app}\Guides\{#Name} - controls.txt"
Name: "{group}\Uninstall {#Name}"; Filename: "{uninstallexe}"

[UninstallDelete]
Type: filesandordirs; Name: "{commoncf64}\VST3\{#Bundle}"
