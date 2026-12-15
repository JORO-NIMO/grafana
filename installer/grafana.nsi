Unicode true
RequestExecutionLevel user
SetCompressor /SOLID lzma
!cd ".."

!ifndef APP_VERSION
  !define APP_VERSION "1.2.0"
!endif

!ifndef BINARY_PATH
  !define BINARY_PATH "target\release\grafana.exe"
!endif

!define APP_NAME "Safe Spaces Grafana"

Name "${APP_NAME} ${APP_VERSION}"
OutFile "target\installer\release\Safe-Spaces-Grafana-Setup-${APP_VERSION}.exe"
InstallDir "$LOCALAPPDATA\SafeSpacesGrafana"
InstallDirRegKey HKCU "Software\SafeSpacesGrafana" "InstallDir"

Page directory
Page instfiles
UninstPage uninstConfirm
UninstPage instfiles

Section "Install ${APP_NAME}" SEC_MAIN
  SetOutPath "$INSTDIR"
  File /oname=grafana.exe "${BINARY_PATH}"
  File "installer\Launch-Grafana.ps1"

  SetOutPath "$INSTDIR\web"
  File /r "web\*.*"

  CreateDirectory "$INSTDIR\data"
  WriteRegStr HKCU "Software\SafeSpacesGrafana" "InstallDir" "$INSTDIR"
  WriteUninstaller "$INSTDIR\Uninstall.exe"

  CreateDirectory "$SMPROGRAMS\Safe Spaces Grafana"
  CreateShortCut "$SMPROGRAMS\Safe Spaces Grafana\Launch Grafana.lnk" "$SYSDIR\WindowsPowerShell\v1.0\powershell.exe" "-NoProfile -File $\"$INSTDIR\Launch-Grafana.ps1$\"" "$INSTDIR\grafana.exe"
  CreateShortCut "$SMPROGRAMS\Safe Spaces Grafana\Uninstall Grafana.lnk" "$INSTDIR\Uninstall.exe"
SectionEnd

Section "Uninstall"
  Delete "$SMPROGRAMS\Safe Spaces Grafana\Launch Grafana.lnk"
  Delete "$SMPROGRAMS\Safe Spaces Grafana\Uninstall Grafana.lnk"
  RMDir "$SMPROGRAMS\Safe Spaces Grafana"
  Delete "$INSTDIR\grafana.exe"
  Delete "$INSTDIR\Launch-Grafana.ps1"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir /r "$INSTDIR\web"
  ; Preserve the local vault so uninstalling the application does not erase user data.
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "Software\SafeSpacesGrafana"
SectionEnd
