rem 
rem Copy of source code to a folder
rem Xavier Frigoler 16.06.2014
rem

set jahr=%date:~-4%
set tag=%date:~-10,2%
set monat=%date:~-7,2%

xcopy C:\Projekte\LaDIS_Test\*.pas C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\ /Y
xcopy C:\Projekte\LaDIS_Test\*.dfm C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\ /Y
xcopy C:\Projekte\LaDIS_Test\*.dpr C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\ /Y
xcopy C:\Projekte\LaDIS_Test\*.dproj C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\ /Y
xcopy C:\Projekte\LaDIS_Test\*.mpb C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\ /Y

xcopy C:\Projekte\LaDIS_Test\Test\*.pas C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Test\ /Y
xcopy C:\Projekte\LaDIS_Test\Test\*.dfm C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Test\ /Y
xcopy C:\Projekte\LaDIS_Test\Test\*.dpr C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Test\ /Y
xcopy C:\Projekte\LaDIS_Test\Test\*.dproj C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Test\ /Y

xcopy C:\Projekte\LaDIS_Test\Tilkal\*.pas C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Tilkal\ /Y
xcopy C:\Projekte\LaDIS_Test\Tilkal\*.dfm C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Tilkal\ /Y
xcopy C:\Projekte\LaDIS_Test\Tilkal\*.dpr C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Tilkal\ /Y
xcopy C:\Projekte\LaDIS_Test\Tilkal\*.dproj C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Tilkal\ /Y

set jahr=
set tag=
set monat=
