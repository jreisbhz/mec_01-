# NoMe Oficina — Sistema de Gerenciamento de Oficina Mecânica

**Versão:** 1.0.0  
**Tecnologia:** Delphi 11 (Alexandria) · MySQL 8.x · FireDAC · Padrão MVC  
**Status:** Módulo 0 — Fundação concluído ✅

---

## 📁 Estrutura do Projeto

```
NoMeOficina/
│
├── SQL/
│   └── 01_CreateDatabase.sql      ← Script completo do banco (rodar primeiro!)
│
├── Infra/                         ← Infraestrutura (independe de módulo)
│   ├── uConexaoDB.pas             ← Singleton de conexão FireDAC + MySQL
│   ├── uModelBase.pas             ← Classes base: TModelBase, TDAOBase, TControllerBase
│   └── uConfig.pas                ← Leitura de config (INI + banco)
│
├── Model/                         ← Camada Model (entidades + DAOs)
│   ├── uClienteModel.pas          ← TClienteModel + TClienteDAO
│   ├── uVeiculoModel.pas          ← (Módulo 1)
│   ├── uFuncionarioModel.pas      ← (Módulo 1)
│   ├── uPecaModel.pas             ← (Módulo 1)
│   ├── uServicoModel.pas          ← (Módulo 1)
│   ├── uOSModel.pas               ← TOSModel + TOSDAO ★ núcleo do sistema
│   ├── uEstoqueModel.pas          ← (Módulo 2)
│   └── uFinanceiroModel.pas       ← (Módulo 3)
│
├── Controller/                    ← Camada Controller (regras de negócio)
│   ├── uClienteController.pas     ← TClienteController
│   ├── uOSController.pas          ← (Módulo 2)
│   ├── uEstoqueController.pas     ← (Módulo 2)
│   └── uFinanceiroController.pas  ← (Módulo 3)
│
├── View/                          ← Camada View (formulários Delphi)
│   ├── fLogin.pas                 ← (Módulo 1)
│   ├── fPrincipal.pas             ← (Módulo 1)
│   ├── fCadCliente.pas            ← (Módulo 1)
│   ├── fCadVeiculo.pas            ← (Módulo 1)
│   ├── fOS.pas                    ← (Módulo 2)
│   └── fDashboard.pas             ← (Módulo 4)
│
└── Config/
    └── NoMeOficina.ini            ← Gerado automaticamente na 1ª execução
```

---

## 🗄️ Banco de Dados — Tabelas Criadas

| Tabela | Descrição |
|--------|-----------|
| `tb_config` | Parâmetros do sistema |
| `tb_perfil` | Perfis de acesso |
| `tb_usuario` | Usuários do sistema |
| `tb_cliente` | Cadastro de clientes |
| `tb_veiculo` | Veículos dos clientes |
| `tb_categoria` | Categorias de serviços e peças |
| `tb_servico` | Tabela de serviços |
| `tb_unidade` | Unidades de medida |
| `tb_fornecedor` | Fornecedores |
| `tb_peca` | Peças e estoque |
| `tb_estoque_movto` | Movimentações de estoque |
| `tb_funcionario` | Funcionários / mecânicos |
| `tb_os` | Ordens de Serviço |
| `tb_os_servico` | Itens de serviço da OS |
| `tb_os_peca` | Itens de peça da OS |
| `tb_checklist_item` | Itens padrão do checklist |
| `tb_checklist_os` | Checklist vinculado a uma OS |
| `tb_agendamento` | Agenda da oficina |
| `tb_conta_receber` | Contas a receber |
| `tb_conta_pagar` | Contas a pagar |
| `tb_caixa` | Movimentações de caixa |
| `tb_log` | Log de auditoria |

**Views:** `vw_os_resumo` · `vw_estoque_critico` · `vw_contas_vencer`  
**Procedures:** `sp_proximo_numero_os` · `sp_fechar_os`

---

## 🚀 Como Iniciar o Projeto no Delphi 11

### 1. Banco de Dados
```sql
-- No MySQL Workbench ou terminal:
mysql -u root -p < SQL/01_CreateDatabase.sql
```

### 2. Criar o Projeto Delphi
1. Abrir Delphi 11 → **File → New → VCL Forms Application**
2. Salvar como `NoMeOficina.dpr`
3. Adicionar os paths nas **Project Options → Search Path**:
   ```
   .\Infra;.\Model;.\Controller;.\View
   ```

### 3. Componentes Necessários (já inclusos no Delphi 11)
- **FireDAC** — conexão MySQL (incluso)
- **TFDPhysMySQLDriverLink** — arrastar para o DataModule
- Para relatórios: **FastReport** (opcional, mas recomendado)

### 4. DataModule Principal
Criar um `TDataModule` (ex: `dmPrincipal`) e adicionar:
```pascal
// Na unit do DataModule:
uses uConexaoDB, uConfig;

procedure TdmPrincipal.DataModuleCreate(Sender: TObject);
var
  cfg: TConfigConexao;
begin
  cfg := TConfig.GetInstance.Conexao;
  TConexaoDB.GetInstance.Conectar(
    cfg.Host, cfg.Porta, cfg.Banco, cfg.Usuario, cfg.Senha);
end;
```

### 5. Exemplo de Uso — Salvar um Cliente
```pascal
uses uClienteModel, uClienteController;

procedure TfCadCliente.btnSalvarClick(Sender: TObject);
var
  ctrl: TClienteController;
  cli: TClienteModel;
begin
  ctrl := TClienteController.Create;
  cli  := TClienteModel.Create;
  try
    cli.TipoPessoa := 'F';
    cli.Nome       := edtNome.Text;
    cli.CpfCnpj    := edtCPF.Text;
    cli.Celular    := edtCelular.Text;
    cli.Email      := edtEmail.Text;

    if ctrl.Salvar(cli) then
      ShowMessage('Cliente salvo com sucesso! ID: ' + cli.ID.ToString)
    else
      ShowMessage('Erro: ' + ctrl.UltimoErro);
  finally
    cli.Free;
    ctrl.Free;
  end;
end;
```

### 6. Exemplo de Uso — Abrir uma OS
```pascal
uses uOSModel;

procedure TfOS.btnNovaOSClick(Sender: TObject);
var
  dao: TOSDAO;
  os: TOSModel;
  sv: TItemServicoOS;
begin
  dao := TOSDAO.Create;
  os  := TOSModel.Create;
  try
    os.IdCliente       := FIdClienteSelecionado;
    os.IdVeiculo       := FIdVeiculoSelecionado;
    os.KmEntrada       := StrToIntDef(edtKm.Text, 0);
    os.DefeitoRelatado := memoDefeito.Text;

    // Adicionar serviço
    sv := TItemServicoOS.Create;
    sv.Descricao   := 'Troca de óleo e filtro';
    sv.Quantidade  := 1;
    sv.ValorUnit   := 120.00;
    sv.GarantiaDias:= 90;
    os.Servicos.Add(sv);

    os.RecalcularTotais;
    os.ID := dao.Inserir(os);
    ShowMessage('OS criada: ' + os.Numero);
  finally
    os.Free;
    dao.Free;
  end;
end;
```

---

## 📦 Roadmap de Módulos

### ✅ Módulo 0 — Fundação (CONCLUÍDO)
- [x] Script SQL completo (22 tabelas + views + procedures)
- [x] `uConexaoDB` — conexão Singleton FireDAC+MySQL
- [x] `uModelBase` — classes base MVC (`TModelBase`, `TDAOBase<T>`, `TControllerBase<T,D>`)
- [x] `uConfig` — configuração por INI + banco
- [x] `uClienteModel` — Model + DAO completo de clientes
- [x] `uClienteController` — Controller de clientes
- [x] `uOSModel` — Model + DAO completo de OS (núcleo do sistema)

### 🔜 Módulo 1 — Cadastros
- [ ] `uVeiculoModel` + Controller
- [ ] `uFuncionarioModel` + Controller
- [ ] `uPecaModel` / `uServicoModel` + Controllers
- [ ] View: `fLogin`, `fPrincipal`, `fCadCliente`, `fCadVeiculo`
- [ ] View: `fCadFuncionario`, `fCadPeca`, `fCadServico`

### 🔜 Módulo 2 — Operacional
- [ ] `uOSController` — Controller completo de OS
- [ ] `uEstoqueModel` + Controller
- [ ] View: `fOS` (formulário completo de OS com abas)
- [ ] View: `fAgendamento` (calendário visual)
- [ ] View: `fChecklist`

### 🔜 Módulo 3 — Financeiro
- [ ] `uFinanceiroModel` — Receber, Pagar, Caixa
- [ ] `uFinanceiroController`
- [ ] View: `fContasReceber`, `fContasPagar`, `fCaixa`

### 🔜 Módulo 4 — Relatórios & Dashboard
- [ ] Dashboard com indicadores em tempo real
- [ ] Relatórios de OS por período
- [ ] Relatório de faturamento
- [ ] Controle de estoque crítico
- [ ] Impressão de OS (FastReport)

---

## ⚙️ Configuração do INI (gerado automaticamente)

```ini
[Conexao]
Host=localhost
Porta=3306
Banco=nome_oficina
Usuario=root
Senha=sua_senha_aqui
```

---

## 🔐 Usuário Padrão
- **Login:** `admin`
- **Senha:** `admin123`
- Trocar na primeira execução em Configurações → Usuários

---

## 📋 Convenções do Projeto

| Item | Convenção |
|------|-----------|
| Units de Model | `uNomeModel.pas` |
| Units de Controller | `uNomeController.pas` |
| Formulários (View) | `fNomeForm.pas` |
| Prefixo de campos private | `F` (ex: `FNome`) |
| Prefixo de parâmetros | `A` (ex: `AIdCliente`) |
| IDs | `TID = Integer` |
| Tabelas banco | `tb_` prefix |
| Views banco | `vw_` prefix |
| Procedures banco | `sp_` prefix |
