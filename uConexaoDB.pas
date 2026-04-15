unit uConexaoDB;
{
  NoMe Oficina - Módulo de Conexão com o Banco de Dados
  Padrão   : Singleton
  Driver   : FireDAC + MySQL
  Versão   : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.Variants,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error,
  FireDAC.UI.Intf, FireDAC.Phys.Intf, FireDAC.Stan.Def,
  FireDAC.Stan.Pool, FireDAC.Stan.Async, FireDAC.Phys,
  FireDAC.Phys.MySQL, FireDAC.Phys.MySQLDef,
  FireDAC.VCLUI.Wait, FireDAC.Comp.Client,
  FireDAC.Stan.Param, FireDAC.DatS, FireDAC.DApt.Intf,
  FireDAC.DApt;

type
  TConexaoDB = class
  private
    FConexao: TFDConnection;
    FDriverLink: TFDPhysMySQLDriverLink;
    class var FInstance: TConexaoDB;
    constructor Create;
    procedure CriarDriverLink;
  public
    destructor Destroy; override;
    class function GetInstance: TConexaoDB;
    class procedure ReleaseInstance;
    function Conectar(const AHost, APorta, ABanco,
      AUsuario, ASenha: string): Boolean;
    procedure Desconectar;
    function EstaConectado: Boolean;
    function GetConexao: TFDConnection;
    function CriarQuery: TFDQuery;
    function ExecutarSQL(const ASQL: string): Integer;
    function ExecutarScalar(const ASQL: string): Variant;
    procedure IniciarTransacao;
    procedure Commit;
    procedure Rollback;
    property Conexao: TFDConnection read FConexao;
  end;

implementation

{ TConexaoDB }

constructor TConexaoDB.Create;
begin
  inherited Create;
  FConexao := TFDConnection.Create(nil);
  CriarDriverLink;
end;

destructor TConexaoDB.Destroy;
begin
  Desconectar;
  FConexao.Free;
  FDriverLink.Free;
  inherited Destroy;
end;

procedure TConexaoDB.CriarDriverLink;
begin
  FDriverLink := TFDPhysMySQLDriverLink.Create(nil);
  // Caminho para a DLL do MySQL — ajuste conforme instalação
  // FDriverLink.VendorLib := 'C:\MySQL\lib\libmysql.dll';
end;

class function TConexaoDB.GetInstance: TConexaoDB;
begin
  if not Assigned(FInstance) then
    FInstance := TConexaoDB.Create;
  Result := FInstance;
end;

class procedure TConexaoDB.ReleaseInstance;
begin
  if Assigned(FInstance) then
    FreeAndNil(FInstance);
end;

function TConexaoDB.Conectar(const AHost, APorta, ABanco,
  AUsuario, ASenha: string): Boolean;
begin
  Result := False;
  if FConexao.Connected then
    FConexao.Close;

  FConexao.DriverName := 'MySQL';
  with FConexao.Params do
  begin
    Clear;
    DriverID := 'MySQL';
    Add('Server='   + AHost);
    Add('Port='     + APorta);
    Add('Database=' + ABanco);
    Add('User_Name='+ AUsuario);
    Add('Password=' + ASenha);
    Add('CharacterSet=utf8mb4');
    Add('LoginTimeout=15');
  end;

  FConexao.ResourceOptions.AutoReconnect := True;
  FConexao.TxOptions.Isolation := xiReadCommitted;

  try
    FConexao.Open;
    Result := FConexao.Connected;
  except
    on E: Exception do
      raise Exception.CreateFmt(
        'Falha ao conectar ao banco de dados.'#13#10'Detalhe: %s', [E.Message]);
  end;
end;

procedure TConexaoDB.Desconectar;
begin
  if FConexao.Connected then
    FConexao.Close;
end;

function TConexaoDB.EstaConectado: Boolean;
begin
  Result := Assigned(FConexao) and FConexao.Connected;
end;

function TConexaoDB.GetConexao: TFDConnection;
begin
  Result := FConexao;
end;

function TConexaoDB.CriarQuery: TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  Result.Connection := FConexao;
end;

function TConexaoDB.ExecutarSQL(const ASQL: string): Integer;
var
  qry: TFDQuery;
begin
  Result := 0;
  qry := CriarQuery;
  try
    qry.SQL.Text := ASQL;
    qry.ExecSQL;
    Result := qry.RowsAffected;
  finally
    qry.Free;
  end;
end;

function TConexaoDB.ExecutarScalar(const ASQL: string): Variant;
var
  qry: TFDQuery;
begin
  Result := Null;
  qry := CriarQuery;
  try
    qry.SQL.Text := ASQL;
    qry.Open;
    if not qry.IsEmpty then
      Result := qry.Fields[0].Value;
  finally
    qry.Free;
  end;
end;

procedure TConexaoDB.IniciarTransacao;
begin
  FConexao.StartTransaction;
end;

procedure TConexaoDB.Commit;
begin
  if FConexao.InTransaction then
    FConexao.Commit;
end;

procedure TConexaoDB.Rollback;
begin
  if FConexao.InTransaction then
    FConexao.Rollback;
end;

initialization
  TConexaoDB.FInstance := nil;

finalization
  TConexaoDB.ReleaseInstance;

end.
