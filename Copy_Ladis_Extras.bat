:: MS 17.11.2021
<<<<<<< HEAD
:: Diese Batch-Datei startet mit einer Eingabeaufforderung, für eine neu zu Installierende Ladis-Version.
:: Die alte Version wird als Backup gesichert. (Z.B Ladis_bis_20211012.exe)
:: Außerdem wird die Dateingabe als Basis zum Anlegen der Spezialversionen von Ladis, die in verschiedenen anderen Batch-Dateien aufgerufen werden.
=======
:: Diese Batch-Datei nimmt die Dateingabe (Die hoffentlich eine Ladis.exe ist) als Basis zum Anlegen der Spezialversionen von Ladis, die in verschiedenen anderen Batch-Dateien aufgerufen werden.
:: Außerdem wird die alte Ladis.exe durch die neue ausgetauscht.
>>>>>>> 893b60dc811c931c0809739994b63cb296cde497
:: Beispiel-Spezial-Version: Ladis_2_Export.exe
:: Wenn die Spezialversionen bereits existieren, wird eine jeweilige Kopie mit dem Format <Dateiname>_bis_ yyyymmdd„“  angelegt.
:: Beispiel-Spezial-Version: Ladis_2_Export_bis_20211117
:: Sollte die Kopie auch schon existieren, wird das Format um einen Buchstaben in der Reihenfolge des Alphabets  bis maximal „H“ erweitert.
:: Beispiel-Spezial-Version:  Ladis_2_Export_bis_20211117_A
echo off
setlocal EnableDelayedExpansion
set mypath=%cd%
set mydate=%date:~6,4%%date:~3,2%%date:~0,2%
rem set NeuLadis=!mypath!\Ladis.exe
set BackupDatei=""
set OriginalDatei=""
set ZielVerzeichnis=C:\Temp
set Done=false
set Eingabe=""


:repeat
	set /P Eingabe=Geben Sie die Ladis-Version ein:
	set Eingabe="!Eingabe!"
    if not exist !Eingabe! (
	    set /P nochmal=Datei existiert nicht --- Nochmal eingeben? [J,N]
		if /I !nochmal!==J (
			goto :repeat
		)
			
        if /I !nochmal!==N (
		    echo 'exit'
			exit 0
        )		
	)
	
call set NeuLadis=!mypath!\!Eingabe!	
for %%D in (Ladis,Ladis_LFDPIS_2DB, Ladis_Pbs_2_Pdf,Ladis_2_Export) DO (
	call set Done=false
	call set BackupDatei=!mypath!\%%D_bis_!mydate!.exe
	call set OriginalDatei=!mypath!\%%D.exe
    rem Prüfen, ob es die BackupDatei schon gibt

	if exist !BackupDatei! (
		rem BackupDatei existiert 
		for %%V in (_A,_B,_C,_D,_E,_F,_G,_H) DO (
			if !Done!==false (
				call set BackupDatei=!mypath!\%%D_bis_!mydate!%%V.exe
				rem Prüfen, ob es die BackupDatei schon gibt
				if not exist !BackupDatei! (
					rem Die BackupDatei existiert nicht 
					call set Done=true
				)
			)
		)
	)
    
	if exist !OriginalDatei! (	
		move !OriginalDatei! !BackupDatei! 
		echo !OriginalDatei! zu !BackupDatei! umbenannt		
	)	
	
	if %%D==Ladis (
		move !NeuLadis! !mypath!\Ladis.exe
		call set NeuLadis=!mypath!\Ladis.exe
	) else if not %%D==Ladis (
		xcopy /y !NeuLadis! !OriginalDatei!* 
	)
	
	echo !OriginalDatei! angelegt
)

pause
exit 0

