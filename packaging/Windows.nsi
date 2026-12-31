Unicode true
!include "MUI2.nsh"
!include "x64.nsh"
!define GAME "熊熊的模拟人生"
!define KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\BearDay"
Name "${GAME} ${VERSION}"
OutFile "${OUTPUT}"
RequestExecutionLevel user
InstallDir "$LOCALAPPDATA\Programs\BearDay"
SetCompressor /FINAL zlib
!define MUI_ICON "${PAYLOAD}/Bear.ico"
!define MUI_UNICON "${PAYLOAD}/Bear.ico"
!define MUI_ABORTWARNING
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES
!define MUI_FINISHPAGE_RUN "$INSTDIR\BearDay.exe"
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "SimpChinese"

Function .onInit
  ${IfNot} ${RunningX64}
    MessageBox MB_ICONSTOP "需要 64 位 Windows。"
    Abort
  ${EndIf}
FunctionEnd

Section
  SetOutPath "$INSTDIR"
  File "${PAYLOAD}/BearDay.exe"
  File "${PAYLOAD}/BearDay.pck"
  File "${PAYLOAD}/Bear.ico"
  File "${PAYLOAD}/Licenses.txt"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  Delete "$DESKTOP\打工熊的一天.lnk"
  Delete "$SMPROGRAMS\打工熊的一天.lnk"
  CreateShortcut "$DESKTOP\${GAME}.lnk" "$INSTDIR\BearDay.exe" "" "$INSTDIR\Bear.ico"
  CreateShortcut "$SMPROGRAMS\${GAME}.lnk" "$INSTDIR\BearDay.exe" "" "$INSTDIR\Bear.ico"
  WriteRegStr HKCU "${KEY}" "DisplayName" "${GAME}"
  WriteRegStr HKCU "${KEY}" "DisplayVersion" "${VERSION}"
  WriteRegStr HKCU "${KEY}" "DisplayIcon" "$INSTDIR\Bear.ico"
  WriteRegStr HKCU "${KEY}" "UninstallString" '$\"$INSTDIR\Uninstall.exe$\"'
SectionEnd

Section "Uninstall"
  Delete "$INSTDIR\BearDay.exe"
  Delete "$INSTDIR\BearDay.pck"
  Delete "$INSTDIR\Bear.ico"
  Delete "$INSTDIR\Licenses.txt"
  Delete "$INSTDIR\Uninstall.exe"
  Delete "$DESKTOP\${GAME}.lnk"
  Delete "$SMPROGRAMS\${GAME}.lnk"
  DeleteRegKey HKCU "${KEY}"
  RMDir "$INSTDIR"
SectionEnd
