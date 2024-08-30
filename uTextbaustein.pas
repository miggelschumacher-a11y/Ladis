unit uTextbaustein;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  TTextbaustein = class(TInterfacedObject)
  private
    type
      TKategoriePriv = (Ohne,
                        NachrichtAnKunde);
  public
    type
      TKategorie = TKategoriePriv;
  end;


implementation



end.
