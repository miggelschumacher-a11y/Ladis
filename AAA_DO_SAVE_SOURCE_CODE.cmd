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

xcopy C:\Projekte\LaDIS_Test\Packages\*.pas C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Packages\ /Y
xcopy C:\Projekte\LaDIS_Test\Packages\*.dfm C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Packages\ /Y
xcopy C:\Projekte\LaDIS_Test\Packages\*.dpr C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Packages\ /Y
xcopy C:\Projekte\LaDIS_Test\Packages\*.dproj C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Packages\ /Y

xcopy C:\Projekte\LaDIS_Test\Packages\Visio\*.pas C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Packages\Visio\ /Y
xcopy C:\Projekte\LaDIS_Test\Packages\Visio\*.dfm C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Packages\Visio\ /Y
xcopy C:\Projekte\LaDIS_Test\Packages\Visio\*.dpr C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Packages\Visio\ /Y
xcopy C:\Projekte\LaDIS_Test\Packages\Visio\*.dproj C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Packages\Visio\ /Y

xcopy C:\Projekte\LaDIS_Test\Packages\Analyse\*.pas C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Packages\Analyse\ /Y
xcopy C:\Projekte\LaDIS_Test\Packages\Analyse\*.dfm C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Packages\Analyse\ /Y
xcopy C:\Projekte\LaDIS_Test\Packages\Analyse\*.dpr C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Packages\Analyse\ /Y
xcopy C:\Projekte\LaDIS_Test\Packages\Analyse\*.dproj C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\Packages\Analyse\ /Y

xcopy C:\Projekte\LaDIS_Test\TCP-Server\*.pas C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\TCP-Server\ /Y
xcopy C:\Projekte\LaDIS_Test\TCP-Server\*.dfm C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\TCP-Server\ /Y
xcopy C:\Projekte\LaDIS_Test\TCP-Server\*.dpr C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\TCP-Server\ /Y
xcopy C:\Projekte\LaDIS_Test\TCP-Server\*.dproj C:\Projekte\LaDIS_Test\SVN\%Jahr%%monat%%tag%\TCP-Server\ /Y


set jahr=
set tag=
set monat=
