unit fUniLab01;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.ExtCtrls, Xml.xmldom, Data.DB, Datasnap.Provider, Xmlxform,
  Datasnap.DBClient, Vcl.Grids, Vcl.DBGrids, Vcl.StdCtrls, Vcl.ComCtrls,
  Vcl.DBCtrls, Xml.XMLIntf, Xml.Win.msxmldom, Xml.XMLDoc,ComObj,ActiveX;


type
  TUniLabForm = class(TForm)
    Panel1: TPanel;
    DBGrid1: TDBGrid;
    tbProp: TClientDataSet;
    srcProp: TDataSource;
    PageControl1: TPageControl;
    TabSheet1: TTabSheet;
    Button1: TButton;
    TabSheet2: TTabSheet;
    DBGrid2: TDBGrid;
    tbRoot: TClientDataSet;
    srcSC: TDataSource;
    xmlUniLab: TXMLTransformProvider;
    Label1: TLabel;
    Label2: TLabel;
    tbGK: TClientDataSet;
    srcGK: TDataSource;
    Panel2: TPanel;
    PageControl2: TPageControl;
    TabSheet3: TTabSheet;
    DBGrid3: TDBGrid;
    Button2: TButton;
    TabSheet4: TTabSheet;
    Label3: TLabel;
    Label4: TLabel;
    DBGrid4: TDBGrid;
    tbPG: TClientDataSet;
    srcPG: TDataSource;
    Panel3: TPanel;
    PageControl3: TPageControl;
    TabSheet5: TTabSheet;
    DBGrid5: TDBGrid;
    Button3: TButton;
    TabSheet6: TTabSheet;
    Label5: TLabel;
    Label6: TLabel;
    DBGrid6: TDBGrid;
    Panel4: TPanel;
    PageControl4: TPageControl;
    TabSheet7: TTabSheet;
    DBGrid7: TDBGrid;
    Button4: TButton;
    TabSheet8: TTabSheet;
    DBGrid9: TDBGrid;
    tbPA: TClientDataSet;
    srcPA: TDataSource;
    Label10: TLabel;
    DBGrid12: TDBGrid;
    DBGrid14: TDBGrid;
    Label12: TLabel;
    Label13: TLabel;
    tbPA_GK: TClientDataSet;
    srcPA_GK: TDataSource;
    TabSheet11: TTabSheet;
    TreeView1: TTreeView;
    tbIL: TClientDataSet;
    srcIL: TDataSource;
    DBGrid18: TDBGrid;
    tbPropxyz: TStringField;
    tbPropname: TStringField;
    tbRootprop: TStringField;
    tbRootname: TStringField;
    tbRootsc: TStringField;
    tbRootst: TStringField;
    tbRootst_version: TStringField;
    tbRootdescription1: TStringField;
    tbRootshelf_life_val: TStringField;
    tbRootshelf_life_unit: TStringField;
    tbRootsampling_date: TStringField;
    tbRootcreation_date: TStringField;
    tbRootcreated_by: TStringField;
    tbRootexec_start_date: TStringField;
    tbRootexec_end_date: TStringField;
    tbRootpriority: TStringField;
    tbRootlabel_format: TStringField;
    tbRootdescr_doc: TStringField;
    tbRootdescr_doc_version: TStringField;
    tbRootrq: TStringField;
    tbRootsd: TStringField;
    tbRootdate1: TStringField;
    tbRootdate2: TStringField;
    tbRootdate3: TStringField;
    tbRootdate4: TStringField;
    tbRootdate5: TStringField;
    tbRootallow_any_pp: TStringField;
    tbRootsc_class: TStringField;
    tbRootlog_hs1: TStringField;
    tbRootlog_hs_details1: TStringField;
    tbRootallow_modify1: TStringField;
    tbRootar1: TStringField;
    tbRootactive1: TStringField;
    tbRootlc1: TStringField;
    tbRootlc_version1: TStringField;
    tbRootss1: TStringField;
    tbRootauls1: TStringField;
    tbRootic: TStringField;
    tbRooticnode: TStringField;
    tbRootip_version: TStringField;
    tbRootdescription2: TStringField;
    tbRootwinsize_x: TStringField;
    tbRootwinsize_y: TStringField;
    tbRootis_protected: TStringField;
    tbRoothidden: TStringField;
    tbRootmanually_added: TStringField;
    tbRootnext_ii: TStringField;
    tbRootic_class: TStringField;
    tbRootlog_hs2: TStringField;
    tbRootlog_hs_details2: TStringField;
    tbRootallow_modify2: TStringField;
    tbRootar2: TStringField;
    tbRootactive2: TStringField;
    tbRootlc2: TStringField;
    tbRootlc_version2: TStringField;
    tbRootss2: TStringField;
    tbRootauls2: TStringField;
    tbRootGK: TDataSetField;
    tbRootPG: TDataSetField;
    tbRootII: TDataSetField;
    xmlProp: TXMLTransformProvider;
    tbGKgk: TStringField;
    tbGKgk_version: TStringField;
    tbGKvalue: TStringField;
    tbGKdescription: TStringField;
    tbGKis_protected: TStringField;
    tbGKvalue_unique: TStringField;
    tbGKsingle_valued: TStringField;
    tbGKnew_val_allowed: TStringField;
    tbGKmandatory: TStringField;
    tbGKvalue_list_tp: TStringField;
    tbGKdsp_rows: TStringField;
    tbPGpg: TStringField;
    tbPGpgnode: TStringField;
    tbPGpp_version: TStringField;
    tbPGpp_key1: TStringField;
    tbPGpp_key2: TStringField;
    tbPGpp_key3: TStringField;
    tbPGpp_key4: TStringField;
    tbPGpp_key5: TStringField;
    tbPGdescription: TStringField;
    tbPGvalue_f: TStringField;
    tbPGvalue_s: TStringField;
    tbPGunit: TStringField;
    tbPGexec_start_date: TStringField;
    tbPGexec_end_date: TStringField;
    tbPGexecutor: TStringField;
    tbPGplanned_executor: TStringField;
    tbPGmanually_entered: TStringField;
    tbPGassign_date: TStringField;
    tbPGassigned_by: TStringField;
    tbPGmanually_added: TStringField;
    tbPGformat: TStringField;
    tbPGconfirm_assign: TStringField;
    tbPGallow_any_pr: TStringField;
    tbPGnever_create_methods: TStringField;
    tbPGdelay: TStringField;
    tbPGdelay_unit: TStringField;
    tbPGlog_hs: TStringField;
    tbPGlog_hs_details: TStringField;
    tbPGreanalysis: TStringField;
    tbPGpg_class: TStringField;
    tbPGallow_modify: TStringField;
    tbPGactive: TStringField;
    tbPGlc: TStringField;
    tbPGlc_version: TStringField;
    tbPGss: TStringField;
    tbPGauls: TStringField;
    tbPGPA: TDataSetField;
    tbPApa: TStringField;
    tbPApanode: TStringField;
    tbPApr_version: TStringField;
    tbPAdescription1: TStringField;
    tbPAvalue_f1: TStringField;
    tbPAvalue_s1: TStringField;
    tbPAunit1: TStringField;
    tbPAexec_start_date1: TStringField;
    tbPAexec_end_date1: TStringField;
    tbPAexecutor1: TStringField;
    tbPAplanned_executor1: TStringField;
    tbPAmanually_entered1: TStringField;
    tbPAassign_date1: TStringField;
    tbPAassigned_by1: TStringField;
    tbPAmanually_added1: TStringField;
    tbPAformat1: TStringField;
    tbPAtd_info: TStringField;
    tbPAtd_info_unit: TStringField;
    tbPAconfirm_uid: TStringField;
    tbPAallow_any_me: TStringField;
    tbPAdelay1: TStringField;
    tbPAdelay_unit1: TStringField;
    tbPAmin_nr_results: TStringField;
    tbPAcalc_method: TStringField;
    tbPAcalc_cf: TStringField;
    tbPAalarm_order: TStringField;
    tbPAvalid_specsa: TStringField;
    tbPAvalid_specsb: TStringField;
    tbPAvalid_specsc: TStringField;
    tbPAvalid_limitsa: TStringField;
    tbPAvalid_limitsb: TStringField;
    tbPAvalid_limitsc: TStringField;
    tbPAvalid_targeta: TStringField;
    tbPAvalid_targetb: TStringField;
    tbPAvalid_targetc: TStringField;
    tbPAlog_exceptions: TStringField;
    tbPAreanalysis1: TStringField;
    tbPApa_class: TStringField;
    tbPAlog_hs1: TStringField;
    tbPAlog_hs_details1: TStringField;
    tbPAallow_modify1: TStringField;
    tbPAactive1: TStringField;
    tbPAlc1: TStringField;
    tbPAlc_version1: TStringField;
    tbPAss1: TStringField;
    tbPAspec_set: TStringField;
    tbPAlow_limit: TStringField;
    tbPAhigh_limit: TStringField;
    tbPAlow_spec: TStringField;
    tbPAhigh_spec: TStringField;
    tbPAlow_dev: TStringField;
    tbPArel_low_dev: TStringField;
    tbPAtarget: TStringField;
    tbPAhigh_dev: TStringField;
    tbPArel_high_dev: TStringField;
    tbPAauls1: TStringField;
    tbPAme: TStringField;
    tbPAmenode: TStringField;
    tbPAreanalysis2: TStringField;
    tbPAmt_version: TStringField;
    tbPAdescription2: TStringField;
    tbPAvalue_f2: TStringField;
    tbPAvalue_s2: TStringField;
    tbPAunit2: TStringField;
    tbPAexec_start_date2: TStringField;
    tbPAexec_end_date2: TStringField;
    tbPAexecutor2: TStringField;
    tbPAlab: TStringField;
    tbPAeq: TStringField;
    tbPAeq_version: TStringField;
    tbPAplanned_executor2: TStringField;
    tbPAplanned_eq: TStringField;
    tbPAplanned_eq_version: TStringField;
    tbPAmanually_entered2: TStringField;
    tbPAallow_add: TStringField;
    tbPAassign_date2: TStringField;
    tbPAassigned_by2: TStringField;
    tbPAmanually_added2: TStringField;
    tbPAdelay2: TStringField;
    tbPAdelay_unit2: TStringField;
    tbPAformat2: TStringField;
    tbPAaccuracy: TStringField;
    tbPAreal_cost: TStringField;
    tbPAreal_time: TStringField;
    tbPAcalibration: TStringField;
    tbPAconfirm_complete: TStringField;
    tbPAautorecalc: TStringField;
    tbPAme_result_editable: TStringField;
    tbPAnext_cell: TStringField;
    tbPAsop: TStringField;
    tbPAsop_version: TStringField;
    tbPAplaus_low: TStringField;
    tbPAplaus_high: TStringField;
    tbPAwinsize_x: TStringField;
    tbPAwinsize_y: TStringField;
    tbPAme_class: TStringField;
    tbPAlog_hs2: TStringField;
    tbPAlog_hs_details2: TStringField;
    tbPAallow_modify2: TStringField;
    tbPAar: TStringField;
    tbPAactive2: TStringField;
    tbPAlc2: TStringField;
    tbPAlc_version2: TStringField;
    tbPAss2: TStringField;
    tbPAreanalysedresult: TStringField;
    tbPAauls2: TStringField;
    tbPAmecellls: TStringField;
    tbPAGK: TDataSetField;
    tbPA_GKgk: TStringField;
    tbPA_GKgk_version: TStringField;
    tbPA_GKvalue: TStringField;
    tbPA_GKdescription: TStringField;
    tbPA_GKis_protected: TStringField;
    tbPA_GKvalue_unique: TStringField;
    tbPA_GKsingle_valued: TStringField;
    tbPA_GKnew_val_allowed: TStringField;
    tbPA_GKmandatory: TStringField;
    tbPA_GKvalue_list_tp: TStringField;
    tbPA_GKdsp_rows: TStringField;
    Label8: TLabel;
    DBGrid11: TDBGrid;
    Label7: TLabel;
    DBGrid8: TDBGrid;
    Label9: TLabel;
    XMLDocument1: TXMLDocument;
    TabSheet9: TTabSheet;
    Memo1: TMemo;
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure Button1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private-Deklarationen }
    procedure erzeugeBaum();
    procedure addAllFields(aNode : TTreeNode; aTable : TDataset);
  public
    { Public-Deklarationen }
    class procedure importUniLab();
  end;

implementation

{$R *.dfm}

procedure TUniLabForm.Button1Click(Sender: TObject);
begin
  tbProp.ApplyUpdates(-1);
end;


procedure TUniLabForm.erzeugeBaum;
var
  mRootNode,
  mRootDataNode,
  mTmpNode,
  mZeigNode,
  mZeigNode1,
  mZeigNode2,
  mZeigNode3,
  mZeigNode4,
  mPropNode : TTreeNode;
  i,j,k : integer;
  mZweigName,
  mZweigName1,
  mZweigName2,
  mXML : string;
  mNodePath : WideString;
  mWorkNode1 : IXMLNode;
  mNodeList : IXMLNodeList;
  intfSelect : IDomNodeSelect;
begin
  TreeView1.ClearSelection();
  tbProp.DisableControls;
  tbProp.First;
  mRootNode := TreeView1.Items.Add(nil,'Root');
  mPropNode := TreeView1.Items.AddChildFirst(mRootNode,'Properties');
  while not tbProp.Eof do
  begin
    TreeView1.Items.AddChild(mPropNode,tbPropname.AsString + ' : ' + tbPropxyz.AsString);
    tbProp.Next;
  end;

  mRootDataNode := TreeView1.Items.AddChild(mRootNode,'Root-Data');
  while not tbRoot.Eof do
  begin
    addAllFields(mRootDataNode,tbRoot);
    tbRoot.Next;
  end;

  i := 1;
  mZeigNode := TreeView1.Items.AddChild(mRootNode,'GK');
  tbGK.First;
  while not tbGK.Eof do
  begin
    addAllFields(TreeView1.Items.AddChild(mZeigNode, 'GK'+'-'+IntToStr(i)),tbGK);
    tbGK.Next;
    inc(i);
  end;

  i := 1;
  mZeigNode := TreeView1.Items.AddChild(mRootNode,'IL');
  tbIL.First;
  while not tbIL.Eof do
  begin
    addAllFields(TreeView1.Items.AddChild(mZeigNode, 'IL'+'-'+IntToStr(i)),tbIL);
    tbIL.Next;
    inc(i);
  end;

  i := 1;
  mZeigNode := TreeView1.Items.AddChild(mRootNode,'PG');
  tbPG.First;
  while not tbPG.Eof do
  begin
    mZweigName :=  'PG'+'-'+IntToStr(i);
    mZeigNode1 := TreeView1.Items.AddChild(mZeigNode, mZweigName);
    addAllFields(mZeigNode1,tbPG);
    // PA
    if not tbPA.IsEmpty then
    begin
      j := 1;
      mZeigNode2 := TreeView1.Items.AddChild(mZeigNode1,mZweigName +' -> PA');
      while not tbPA.Eof do
      begin
        mZweigName1 := mZweigName +' -> PA-'+IntToStr(j);
        mZeigNode3 := TreeView1.Items.AddChild(mZeigNode2, mZweigName1);
        addAllFields(mZeigNode3,tbPA );
        // PA_GK
        if not tbPA_GK.IsEmpty then
        begin
          k := 1;
          mZweigName2 := mZweigName1 + ' -> PA-GK';
          mZeigNode4 := TreeView1.Items.AddChild(mZeigNode3,mZweigName2);
          while not tbPA_GK.Eof do
          begin
            addAllFields(TreeView1.Items.AddChild(mZeigNode4, mZweigName2+'-'+IntToStr(k)),tbPA_GK);
            tbPA_GK.Next;
            inc(k);
          end;
        end;
        tbPA.Next;
        inc(j);
      end;
    end;
    tbPG.Next;
    inc(i);
  end;

  XMLDocument1.SaveToXML(mXML);
  mXML := FormatXMLData(mXML);
  XMLDocument1.LoadFromXML(mXML);
  Memo1.Lines.Text := mXML;
  XMLDocument1.SaveToFile(XMLDocument1.FileName);
//  Memo2.Clear;
//  for i := 0 to XMLDocument1.ChildNodes.count-1 do
//  begin
//    mWorkNode1 := XMLDocument1.ChildNodes[i];
//    if(mWorkNode1.ChildNodes.Count > 0)then
//    begin
//
//    end;
//    mWorkNode1 := XMLDocument1.ChildNodes.First;
//    mWorkNode1 := mWorkNode1.AddChild('Intertek-Test',0);
//    mWorkNode1.NodeValue := 'Hello World';
//  end;
//    XMLDocument1.SaveToXML(mXML);
//    mXML := FormatXMLData(mXML);
//  XMLDocument1.LoadFromXML(mXML);
//    XMLDocument1.SaveToFile(XMLDocument1.FileName);


end;

procedure TUniLabForm.addAllFields(aNode : TTreeNode; aTable : TDataset);
var
  i : integer;
  mField : TField;
begin
  for i := 0  to aTable.FieldCount-1 do
  begin
    mField := aTable.Fields[i];
    if not(mField is TDataSetField)then
       TreeView1.Items.AddChild(aNode,mField.FieldName + ' : ' + mField.AsString);
  end;
end;

procedure TUniLabForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  Action := caFree;
end;

procedure TUniLabForm.FormCreate(Sender: TObject);
var
  i : integer;
begin
  // Alle ClientDatasets öffnen
  for I := 0 to ComponentCount-1 do
  begin
    if Components[i] is TClientDataSet then
    begin
       (Components[i] as TClientDataSet).Open;
    end;
  end;

   ErzeugeBaum;
end;

class procedure TUniLabForm.ImportUniLab;
var
  mUniLabForm : TUniLabForm;
begin
   mUniLabForm.Show();
end;

end.
