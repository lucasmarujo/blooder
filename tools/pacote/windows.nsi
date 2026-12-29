Unicode true
SetCompressor /SOLID lzma
RequestExecutionLevel user
ManifestDPIAware true

!include "MUI2.nsh"
!include "x64.nsh"
!include "WinVer.nsh"

!define NAME "Blooder"
!define UNINSTALL_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\Blooder"
!ifndef DATA
  !define DATA "$LOCALAPPDATA\Blooder"
!endif
!ifndef PREFS
  !define PREFS "$APPDATA\Blooder"
!endif
!ifndef ENV_KEY
  !define ENV_KEY "Environment"
!endif
!define RUN_KEY "Software\Microsoft\Windows\CurrentVersion\Run"

Name "${NAME}"
OutFile "${OUT}\Blooder-${VERSION}-windows-x64.exe"
InstallDir "$LOCALAPPDATA\Programs\Blooder"
InstallDirRegKey HKCU "Software\Blooder" "Pasta"
BrandingText "Blooder ${VERSION}"
VIProductVersion "${VERSION}.0"
VIAddVersionKey /LANG=1046 "ProductName" "${NAME}"
VIAddVersionKey /LANG=1046 "FileDescription" "Instalador do Blooder"
VIAddVersionKey /LANG=1046 "FileVersion" "${VERSION}"
VIAddVersionKey /LANG=1046 "LegalCopyright" "Copyright (c) 2026 Lucas Marujo"

!define MUI_ICON "${SOURCE}\pkg\app\blooder.ico"
!define MUI_UNICON "${SOURCE}\pkg\app\blooder.ico"
!define MUI_FINISHPAGE_RUN "$INSTDIR\Blooder.exe"
!define MUI_FINISHPAGE_RUN_TEXT "Abrir o Blooder"

!insertmacro MUI_PAGE_LICENSE "${STAGE}\LICENSE.txt"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "PortugueseBR"

Var Erase

Function .onInit
  ${IfNot} ${RunningX64}
  ${OrIfNot} ${AtLeastWin10}
    MessageBox MB_ICONSTOP "O Blooder precisa do Windows 10 ou 11 de 64 bits." /SD IDOK
    Abort
  ${EndIf}
FunctionEnd

!macro CloseApp un
Function ${un}CloseApp
  FindWindow $0 "" "Blooder"
  ${If} $0 <> 0
    SendMessage $0 16 0 0 /TIMEOUT=3000
    Sleep 1500
  ${EndIf}
  ${If} ${FileExists} "$INSTDIR\bin\blooder.exe"
    nsExec::Exec '"$INSTDIR\bin\blooder.exe" stop'
    Pop $0
  ${EndIf}
FunctionEnd
!macroend
!insertmacro CloseApp ""
!insertmacro CloseApp "un."

Section "Blooder"
  Call CloseApp
  SetOutPath "$INSTDIR"
  ClearErrors
  File "${STAGE}\Blooder.exe"
  File "${STAGE}\LICENSE.txt"
  SetOutPath "$INSTDIR\licencas"
  File "${STAGE}\licencas\*.*"
  SetOutPath "$INSTDIR\bin"
  File "${STAGE}\bin\blooder.exe"
  File "${STAGE}\bin\caminho.ps1"
  SetOutPath "$INSTDIR\bin\engine"
  File "${STAGE}\bin\engine\blooder-agent"
  File "${STAGE}\bin\engine\boot.sh"
  File "${STAGE}\bin\engine\setup.sh"
  ${If} ${Errors}
    MessageBox MB_ICONSTOP "Feche o Blooder e tente de novo." /SD IDOK
    Abort
  ${EndIf}
  SetOutPath "$INSTDIR"
  WriteUninstaller "$INSTDIR\Desinstalar.exe"
  CreateShortcut "$SMPROGRAMS\Blooder.lnk" "$INSTDIR\Blooder.exe"
  nsExec::Exec 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$INSTDIR\bin\caminho.ps1" por "$INSTDIR\bin" "${DATA}\cli" "${ENV_KEY}"'
  Pop $0
  WriteRegStr HKCU "Software\Blooder" "Pasta" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayName" "${NAME}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "Publisher" "Lucas Marujo"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayIcon" "$INSTDIR\Blooder.exe"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "UninstallString" '"$INSTDIR\Desinstalar.exe"'
  WriteRegStr HKCU "${UNINSTALL_KEY}" "QuietUninstallString" '"$INSTDIR\Desinstalar.exe" /S'
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoRepair" 1
  SectionGetSize 0 $0
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "EstimatedSize" $0
SectionEnd

Section "Uninstall"
  StrCpy $Erase 0
  ${If} ${FileExists} "${DATA}\engine\ext4.vhdx"
    MessageBox MB_YESNO|MB_ICONEXCLAMATION|MB_DEFBUTTON2 "Apagar também os containers, imagens e volumes do motor do Blooder?$\r$\n$\r$\nSim: apaga tudo. Não tem volta.$\r$\nNão: guarda tudo para quando você instalar de novo." /SD IDNO IDNO keep
    StrCpy $Erase 1
    keep:
  ${EndIf}
  Call un.CloseApp
  ${If} $Erase == 1
    nsExec::Exec '"$INSTDIR\bin\blooder.exe" remove --apagar-tudo'
    Pop $0
    ${If} $0 != 0
      MessageBox MB_ICONSTOP "Não consegui apagar o motor. Nada foi desinstalado. Tente de novo." /SD IDOK
      Abort
    ${EndIf}
    RMDir /r "${DATA}"
    RMDir /r "${PREFS}"
  ${EndIf}
  nsExec::Exec 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$INSTDIR\bin\caminho.ps1" tirar "$INSTDIR\bin" "${DATA}\cli" "${ENV_KEY}"'
  Pop $0
  DeleteRegValue HKCU "${RUN_KEY}" "Blooder"
  DeleteRegKey HKCU "${UNINSTALL_KEY}"
  DeleteRegKey HKCU "Software\Blooder"
  Delete "$SMPROGRAMS\Blooder.lnk"
  Delete "$INSTDIR\bin\engine\blooder-agent"
  Delete "$INSTDIR\bin\engine\boot.sh"
  Delete "$INSTDIR\bin\engine\setup.sh"
  RMDir "$INSTDIR\bin\engine"
  Delete "$INSTDIR\bin\blooder.exe"
  Delete "$INSTDIR\bin\caminho.ps1"
  RMDir "$INSTDIR\bin"
  Delete "$INSTDIR\Blooder.exe"
  Delete "$INSTDIR\LICENSE.txt"
  RMDir /r "$INSTDIR\licencas"
  Delete "$INSTDIR\Desinstalar.exe"
  RMDir "$INSTDIR"
SectionEnd
