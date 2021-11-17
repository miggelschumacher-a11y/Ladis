:: MS 17.11.2021
:: Diese Batch-Datei nimmt die Ladis.exe als Basis zum Anlegen der Spezialversionen von Ladis, die in verschiedenen anderen Batch-Dateien aufgerufen werden.
:: Beispiel-Spezial-Version: Ladis_2_Export.exe
:: Wenn die Spezialversionen bereits existieren, wird eine jeweilige Kopie mit dem Format <Dateiname>_bis_ yyyymmdd„“  angelegt.
:: Beispiel-Spezial-Version: Ladis_2_Export_bis_20211117
:: Sollte die Kopie auch schon existieren, wird das Format um einen Buchstaben in der Reihenfolge des Alphabets  bis maximal „H“ erweitert.
:: Beispiel-Spezial-Version:  Ladis_2_Export_bis_20211117_A
echo off
setlocal EnableDelayedExpansion
set mypath=%cd%
set mydate=%date:~6,4%%date:~3,2%%date:~0,2%
set Ladis=!mypath!\Ladis.exe
set BackupDatei=""
set OriginalDatei=""
set ZielVerzeichnis=C:\Temp
set Done=false

for %%D in (Ladis_LFDPIS_2DB, Ladis_Pbs_2_Pdf,Ladis_2_Export) DO (
	call set Done=false
	call set BackupDatei=!mypath!\%%D_bis_!mydate!.exe
    call set OriginalDatei=!mypath!\%%D.exe
    rem Prüfen, ob es die BackupDatei schon gibt
	if exist !BackupDatei! (
		rem BackupDatei existiert 
		for %%V in (_A,_B,_C,_D,_E,_F,_G,_H) DO (
			if !Done!==false (
				call set BackupDatei=!mypath!\%%D_bis_!mydate!%%V.exe
				:: Prüfen, ob es die BackupDatei schon gibt
				if not exist !BackupDatei! (
					:: Die BackupDatei existiert nicht 
					call set Done=true
				)
			)
		)
	)
  
	if exist !OriginalDatei! (	
		move !OriginalDatei! !BackupDatei! 
		echo !OriginalDatei! zu !BackupDatei! umbenannt		
	)			
	xcopy /y !Ladis! !OriginalDatei!* 
	echo !OriginalDatei! angelegt
)

pause
exit 0

