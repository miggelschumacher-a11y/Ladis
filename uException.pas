unit uException;

interface

uses
  Windows, Graphics, Messages,Classes, Sysutils, Vcl.Grids,
  System.Generics.Collections;


type
  ELadisException = class(Exception)
  end;

  // Eigene Stille Exception, denn Abort funktioniert in einigen Situationen nicht!?
  EStill = class(ELadisException)
  public
    constructor Create; reintroduce;
  end;

  ESend2WorklistLOG = class(ELadisException)
  end;

  EGLIMS_MitarbeiterNrNichtGefunden = class(ELadisException)
  end;

  ELadisMitarbeiterNrNichtGefunden = class(ELadisException)
  end;

  EConnectionErrorDB = class(ELadisException)
  end;

  EDateiNichtGefunden = class(Exception)
  end;

  EWirkstoffOhneBefund = class(Exception)
  end;

  EBrukerOhneBefund = class(Exception)
  end;

  EGenehmigung = class(Exception)
  end;

  ENetLock = class(Exception)
  end;


implementation

{
****************************************************************************************************************************************************************************************************************************************************** EStill ******************************************************************************************************************************************************************************************************************************************************
}
constructor EStill.Create;
begin
  inherited Create('');
end;

end.
