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
VIAddVersionKey /LANG=1033 "ProductName" "${NAME}"
VIAddVersionKey /LANG=1033 "FileDescription" "Blooder installer"
VIAddVersionKey /LANG=1033 "FileVersion" "${VERSION}"
VIAddVersionKey /LANG=1033 "LegalCopyright" "Copyright (c) 2026 Lucas Marujo"

!define MUI_ICON "${SOURCE}\pkg\app\blooder.ico"
!define MUI_UNICON "${SOURCE}\pkg\app\blooder.ico"
!define MUI_FINISHPAGE_RUN "$INSTDIR\Blooder.exe"
!define MUI_FINISHPAGE_RUN_TEXT "$(OpenApp)"

!insertmacro MUI_PAGE_LICENSE "$(LicenseText)"
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "PortugueseBR"

LicenseLangString LicenseText ${LANG_ENGLISH} "${STAGE}\LICENSE-en.txt"
LicenseLangString LicenseText ${LANG_PORTUGUESEBR} "${STAGE}\LICENSE.txt"
LangString OpenApp ${LANG_ENGLISH} "Open Blooder"
LangString OpenApp ${LANG_PORTUGUESEBR} "Abrir o Blooder"
LangString NeedsWindows ${LANG_ENGLISH} "Blooder needs 64-bit Windows 10 or 11."
LangString NeedsWindows ${LANG_PORTUGUESEBR} "O Blooder precisa do Windows 10 ou 11 de 64 bits."
LangString CloseFirst ${LANG_ENGLISH} "Close Blooder and try again."
LangString CloseFirst ${LANG_PORTUGUESEBR} "Feche o Blooder e tente de novo."
LangString AskErase ${LANG_ENGLISH} "Also delete the containers, images and volumes of the Blooder engine?$\r$\n$\r$\nYes: deletes everything. It cannot be undone.$\r$\nNo: keeps everything for when you install it again."
LangString AskErase ${LANG_PORTUGUESEBR} "Apagar também os containers, imagens e volumes do motor do Blooder?$\r$\n$\r$\nSim: apaga tudo. Não tem volta.$\r$\nNão: guarda tudo para quando você instalar de novo."
LangString EraseFailed ${LANG_ENGLISH} "I could not delete the engine. Nothing was uninstalled. Try again."
LangString EraseFailed ${LANG_PORTUGUESEBR} "Não consegui apagar o motor. Nada foi desinstalado. Tente de novo."

Var Erase

Function .onInit
  ${IfNot} ${RunningX64}
  ${OrIfNot} ${AtLeastWin10}
    MessageBox MB_ICONSTOP "$(NeedsWindows)" /SD IDOK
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

Function KeepPortuguese
  ReadRegStr $0 HKCU "${UNINSTALL_KEY}" "DisplayVersion"
  ${If} $0 == "0.1.0"
  ${OrIf} $0 == "0.2.0"
    ${IfNot} ${FileExists} "${PREFS}\ajustes.json"
      CreateDirectory "${PREFS}"
      FileOpen $1 "${PREFS}\ajustes.json" w
      FileWrite $1 '{"idioma":"pt"}'
      FileClose $1
      ClearErrors
    ${EndIf}
  ${EndIf}
FunctionEnd

Section "Blooder"
  Call CloseApp
  Call KeepPortuguese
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
    MessageBox MB_ICONSTOP "$(CloseFirst)" /SD IDOK
    Abort
  ${EndIf}
  SetOutPath "$INSTDIR"
  Delete "$INSTDIR\Desinstalar.exe"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortcut "$SMPROGRAMS\Blooder.lnk" "$INSTDIR\Blooder.exe"
  nsExec::Exec 'powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$INSTDIR\bin\caminho.ps1" por "$INSTDIR\bin" "${DATA}\cli" "${ENV_KEY}"'
  Pop $0
  WriteRegStr HKCU "Software\Blooder" "Pasta" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayName" "${NAME}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "Publisher" "Lucas Marujo"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "DisplayIcon" "$INSTDIR\Blooder.exe"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "InstallLocation" "$INSTDIR"
  WriteRegStr HKCU "${UNINSTALL_KEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "${UNINSTALL_KEY}" "QuietUninstallString" '"$INSTDIR\Uninstall.exe" /S'
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoModify" 1
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "NoRepair" 1
  SectionGetSize 0 $0
  WriteRegDWORD HKCU "${UNINSTALL_KEY}" "EstimatedSize" $0
SectionEnd

Section "Uninstall"
  StrCpy $Erase 0
  ${If} ${FileExists} "${DATA}\engine\ext4.vhdx"
    MessageBox MB_YESNO|MB_ICONEXCLAMATION|MB_DEFBUTTON2 "$(AskErase)" /SD IDNO IDNO keep
    StrCpy $Erase 1
    keep:
  ${EndIf}
  Call un.CloseApp
  ${If} $Erase == 1
    nsExec::Exec '"$INSTDIR\bin\blooder.exe" remove --apagar-tudo'
    Pop $0
    ${If} $0 != 0
      MessageBox MB_ICONSTOP "$(EraseFailed)" /SD IDOK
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
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
SectionEnd
