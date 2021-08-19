    procedure Mvz2Test;
    var i : integer;
        st : astring;
        Mvz : TMVerzS;
        Stl : TStringlist;
    begin
      Mvz:=TMVerzS.Create;
      Mvz.Assign(NormDirVz+'Test.ves',20,1);
      i:=100000;
      while Mvz.Anzahl<10000 do
        begin
          Mvz.InsertStr(Stri(1000000+Mvz.Anzahl),i);
          i:=i+1;
        end;
      ZurInfo('Dateigröße ist jetzt '+Stri(Mvz.Anzahl));
      Stl:=TStringlist.Create;
      Randomize;
      for i:=0 to 1000 do
        begin
          st:=Stri(PCnr)+'-A'+Strr(Random(50000));
          Stl.Add(st);
          Mvz.InsertStr(st,i+PcNr*10000);
        end;
      for i:=0 to 1000 do
        begin
          st:=Ansistring(Stl[i]);
          Mvz.DeleteStr(st,i+PcNr*10000);
        end;
      ZurInfo('Test beendet');
    end;
