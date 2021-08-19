unit uNevisConst;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs, uPruefParaConst;

type
  TNevisConst = class(TPruefParaConst)
  public
    type
      TSpalten = (
          Columna1,
          Columna2,
          SampleIntertek,
          SampleApisolNevis,
          SampleApisol2,
          Columna6,
          TestCode,
          NumberIdentifApisol,
          Parameter,
          Result,
          Columna11,
          Columna12,
          Columna13,
          MaxWertGruen,
          MaxWertGelb,
          MaxWertNn,
          MaxWertNb
        );
     const
        NevisSpalten: array[TSpalten] of string[25] =
        (
         // Die Spalten-Titel, so wie sie vom Kunden in der Beispiel-Excel-Datei kamen.
          'Columna1',
          'Columna2',
          'SAMPLE INTERTEK',
          'SAMPLE APISOL-NEVIS',
          'SAMPLE APISOL 2',
          'Columna6',
          'TEST CODE',
          'NUMBER IDENTIF.APISOL',
          'PARAMETER',
          'RESULT',
          'Columna11',
          'Columna12',
          'Columna13',
          // Hilfsspalten, die nicht uebertragen werden
          TPruefParaConst.MaxWertGruen,
          TPruefParaConst.MaxWertGelb,
          TPruefParaConst.MaxWertNN,
          TPruefParaConst.MaxWertNB
       );
  end;


implementation



end.
