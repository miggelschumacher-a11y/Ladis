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

xcopy C:\Projekte\LaDIS_Test\Test\*.pas C:\Projekte\LaDIS_Test\SVN\Test\%Jahr%%monat%%tag%\ /Y
xcopy C:\Projekte\LaDIS_Test\Test\*.dfm C:\Projekte\LaDIS_Test\SVN\Test\%Jahr%%monat%%tag%\ /Y
xcopy C:\Projekte\LaDIS_Test\Test\*.dpr C:\Projekte\LaDIS_Test\SVN\Test\%Jahr%%monat%%tag%\ /Y
xcopy C:\Projekte\LaDIS_Test\Test\*.dproj C:\Projekte\LaDIS_Test\SVN\Test\%Jahr%%monat%%tag%\ /Y

set jahr=
set tag=
set monat=
