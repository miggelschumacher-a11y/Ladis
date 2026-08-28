unit uCloner;

interface

uses
  SysUtils, Windows, Messages, Classes, Graphics, Controls, Forms, Dialogs;

type
  /// <summary>
  /// TCloner ist eine Utility-Klasse für das Klonen von Objekten.
  /// Sie bietet generische Methoden zur Erstellung von tiefen Kopien (Deep Copy) von Objektinstanzen.
  /// </summary>
  TCloner = class(TObject)
  public
    /// <summary>
    /// Die Methode serialisiert das Quellobjekt in einen TMemoryStream,
    /// deserialisiert es anschließend und schreibt den Inhalt in das Zielobjekt.
    /// Dies funktioniert für alle Typen, die WriteData und ReadData unterstützen.
    /// <param name="aQuelle">
    /// Das Quellobjekt, das kopiert werden soll.
    /// Muss ein Typ sein, der Serialisierung unterstützt (z.B. TPersistent-Derivate).
    /// </param>
    /// <param name="aZiel">
    /// Das Zielobjekt, in das der Inhalt der Quelle kopiert wird.
    /// Das Zielobjekt muss bereits instanziiert sein.
    /// Sein bisheriger Inhalt wird überschrieben.
    /// </param>
    /// <remarks>
    /// Verwendungsbeispiel:
    /// <code>
    /// var
    /// Obj1, Obj2: TMyObject;
    /// begin
    /// Obj1 := TMyObject.Create;
    /// Obj1.Name := 'Original';
    /// 
    /// Obj2 := TMyObject.Create;
    /// TCloner.StaticClone<TMyObject>(Obj1, Obj2);
    /// // Obj2 enthält jetzt eine vollständige Kopie von Obj1
    /// 
    /// Obj1.Free;
    /// Obj2.Free;
    /// end;
    /// </code>
    /// </remarks>
    /// <exception cref="EStreamError">
    /// </summary>
    class procedure StaticClone<T>(aQuelle: T; out aZiel: T); static;
  end;


implementation

{
  ****************************************************************************************************
  TCloner
  ****************************************************************************************************
  Utility-Klasse für Objekt-Kloning mittels Serialisierung/Deserialisierung.
  Verwendet TMemoryStream für die tiefe Kopie von Objektinstanzen.
}

{
*************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************** TCloner ****************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************************
}
/// <summary>
/// Die Methode serialisiert das Quellobjekt in einen TMemoryStream,
/// deserialisiert es anschließend und schreibt den Inhalt in das Zielobjekt.
/// Dies funktioniert für alle Typen, die WriteData und ReadData unterstützen.
/// <param name="aQuelle">
/// Das Quellobjekt, das kopiert werden soll.
/// Muss ein Typ sein, der Serialisierung unterstützt (z.B. TPersistent-Derivate).
/// </param>
/// <param name="aZiel">
/// Das Zielobjekt, in das der Inhalt der Quelle kopiert wird.
/// Das Zielobjekt muss bereits instanziiert sein.
/// Sein bisheriger Inhalt wird überschrieben.
/// </param>
/// <remarks>
/// Verwendungsbeispiel:
/// <code>
/// var
/// Obj1, Obj2: TMyObject;
/// begin
/// Obj1 := TMyObject.Create;
/// Obj1.Name := 'Original';
/// 
/// Obj2 := TMyObject.Create;
/// TCloner.StaticClone<TMyObject>(Obj1, Obj2);
/// // Obj2 enthält jetzt eine vollständige Kopie von Obj1
/// 
/// Obj1.Free;
/// Obj2.Free;
/// end;
/// </code>
/// </remarks>
/// <exception cref="EStreamError">
/// </summary>
class procedure TCloner.StaticClone<T>(aQuelle: T; out aZiel: T);
var
  mMemStream: TMemoryStream;
begin
  // MemoryStream für Serialisierung erstellen
  mMemStream := TMemoryStream.Create;
  try
    // Quellobjekt in den Stream schreiben (Serialisierung)
    mMemStream.WriteData(aQuelle);

    // Stream-Position auf den Anfang zurücksetzen
    mMemStream.Position := 0;

    // Stream-Inhalt in das Zielobjekt lesen (Deserialisierung)
    mMemStream.ReadData(aZiel);
  finally
    // MemoryStream immer freigeben, auch bei Fehlern
    mMemStream.Free;
  end;
end;

end.
