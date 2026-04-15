unit uConfig;
{
  NoMe Oficina - Gerenciamento de Configurações
  Lê do arquivo INI (conexão) e do banco de dados (parâmetros do sistema)
  Versão : 1.0.0
}

interface

uses
  System.SysUtils, System.Classes, System.IniFiles, System.Variants,
  uConexaoDB;

type
  TConfigConexao = record
    Host    : string;
    Porta   : string;
    Banco   : string;
    Usuario : string;
    Senha   : string;
  end;

  TConfig = class
  private
    FIniPath: string;
    FConexao: TConfigConexao;
    FOficinaID: Integer;
    class var FInstance: TConfig;
    constructor Create;
  public
    class function GetInstance: TConfig;
    procedure CarregarConexao;
    procedure SalvarConexao(const AConfig: TConfigConexao);
    function LerParametro(const AChave: string;
      const ADefault: string = ''): string;
    procedure GravarParametro(const AChave, AValor: string);
    // Atalhos para parâmetros comuns
    function OficinaNome: string;
    function GarantiaPadrao: Integer;
    function OSPrefixo: string;
    function EstoqueAlerta: Integer;
    property Conexao: TConfigConexao read FConexao;
  end;

implementation

const
  INI_SECTION_DB = 'Conexao';
  INI_FILE_NAME  = 'NoMeOficina.ini';

{ TConfig }

constructor TConfig.Create;
begin
  inherited Create;
  FIniPath := ExtractFilePath(ParamStr(0)) + INI_FILE_NAME;
  CarregarConexao;
end;

class function TConfig.GetInstance: TConfig;
begin
  if not Assigned(FInstance) then
    FInstance := TConfig.Create;
  Result := FInstance;
end;

procedure TConfig.CarregarConexao;
var
  Ini: TIniFile;
begin
  Ini := TIniFile.Create(FIniPath);
  try
    FConexao.Host    := Ini.ReadString(INI_SECTION_DB, 'Host',    'localhost');
    FConexao.Porta   := Ini.ReadString(INI_SECTION_DB, 'Porta',   '3306');
    FConexao.Banco   := Ini.ReadString(INI_SECTION_DB, 'Banco',   'nome_oficina');
    FConexao.Usuario := Ini.ReadString(INI_SECTION_DB, 'Usuario', 'root');
    FConexao.Senha   := Ini.ReadString(INI_SECTION_DB, 'Senha',   '');
  finally
    Ini.Free;
  end;
end;

procedure TConfig.SalvarConexao(const AConfig: TConfigConexao);
var
  Ini: TIniFile;
begin
  FConexao := AConfig;
  Ini := TIniFile.Create(FIniPath);
  try
    Ini.WriteString(INI_SECTION_DB, 'Host',    AConfig.Host);
    Ini.WriteString(INI_SECTION_DB, 'Porta',   AConfig.Porta);
    Ini.WriteString(INI_SECTION_DB, 'Banco',   AConfig.Banco);
    Ini.WriteString(INI_SECTION_DB, 'Usuario', AConfig.Usuario);
    Ini.WriteString(INI_SECTION_DB, 'Senha',   AConfig.Senha);
  finally
    Ini.Free;
  end;
end;

function TConfig.LerParametro(const AChave: string;
  const ADefault: string): string;
var
  DB: TConexaoDB;
  v: Variant;
begin
  Result := ADefault;
  try
    DB := TConexaoDB.GetInstance;
    if DB.EstaConectado then
    begin
      v := DB.ExecutarScalar(
        Format('SELECT valor FROM tb_config WHERE chave = ''%s'' LIMIT 1', [AChave]));
      if not VarIsNull(v) then
        Result := VarToStr(v);
    end;
  except
    Result := ADefault;
  end;
end;

procedure TConfig.GravarParametro(const AChave, AValor: string);
var
  DB: TConexaoDB;
begin
  DB := TConexaoDB.GetInstance;
  if DB.EstaConectado then
    DB.ExecutarSQL(Format(
      'INSERT INTO tb_config (chave, valor) VALUES (''%s'',''%s'') ' +
      'ON DUPLICATE KEY UPDATE valor = ''%s''',
      [AChave, AValor, AValor]));
end;

function TConfig.OficinaNome: string;
begin
  Result := LerParametro('oficina_nome', 'NoMe Oficina');
end;

function TConfig.GarantiaPadrao: Integer;
begin
  Result := StrToIntDef(LerParametro('garantia_padrao', '90'), 90);
end;

function TConfig.OSPrefixo: string;
begin
  Result := LerParametro('os_prefixo', 'OS');
end;

function TConfig.EstoqueAlerta: Integer;
begin
  Result := StrToIntDef(LerParametro('estoque_alerta', '5'), 5);
end;

initialization
  TConfig.FInstance := nil;

finalization
  if Assigned(TConfig.FInstance) then
    FreeAndNil(TConfig.FInstance);

end.
