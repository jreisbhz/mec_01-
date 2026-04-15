# Guia de Implantação e Fluxo do Sistema (Delphi 11)

Este documento descreve detalhadamente o passo a passo para abrir, compilar e entender o funcionamento interno (linha por linha) do sistema **NoMe Oficina** utilizando a IDE do **Delphi 11**.

---

## 🏗️ 1. Passo a Passo: Implantação na IDE Delphi 11

Este é o procedimento para carregar o projeto corretamente no seu ambiente de desenvolvimento.

**Passo 1: Abertura do Projeto**
1. Abra o **Delphi 11 / RAD Studio 11**.
2. No menu superior, vá em `File` -> `Open Project...` (ou pressione `Ctrl+F11`).
3. Navegue até o diretório `C:\04\`.
4. Procure e selecione o arquivo **`NoMeOficina.dproj`** (Arquivo de projeto principal).
5. Clique em `Open`. No Project Explorer (normalmente à direita), todas as *units* (.pas) e formulários (.dfm) vão carregar na árvore do projeto.

**Passo 2: Configuração do Banco de Dados (FireDAC)**
1. O sistema depende do MySQL 8 rodando localmente.
2. Certifique-se de que o **XAMPP / WampServer** (ou o serviço MySQL) esteja iniciado na máquina.
3. Se desejar alterar alguma credencial de banco, abra o arquivo genérico `uConfig.pas`, pois as credenciais dinâmicas do MVC leem dessas constantes, mas todas convergem para `uConexaoDB.pas`. O sistema, por padrão, tentará se conectar via FireDAC ao banco `nome_oficina` usando root/senha em branco (ou configurada por você no banco local).

**Passo 3: Compilação e Execução**
1. Para Validar se a sintaxe está perfeita: Pressione `Ctrl + F9` (Build Project). Aguarde a barra verde dizendo `Success`.
2. Para Rodar o projeto pelo Delphi: Pressione `F9` (Run) ou clique no botão verde de **Play** na barra superior.

---

## ⚙️ 2. Fluxo de Funcionamento (Passo a Passo Linha por Linha)

Para dominar o projeto, entenda como ocorre o ciclo de vida do programa com base no arquivo central do sistema.

### Fase 1: A Origem (NoMeOficina.dpr)
Tudo começa no arquivo `NoMeOficina.dpr`. Este é o cérebro que liga o executável aos componentes VCL.

```delphi
program NoMeOficina; // Linha declarativa que define que compilaremos um executável (.exe).

uses
  Vcl.Forms, // Biblioteca central da VCL gerencia telas (formulários).
  Vcl.Controls, // Controles visuais básicos do windows.
  uConexaoDB in 'uConexaoDB.pas', // Nossa classe Singleton de banco (FireDAC)
...
// Demais uses referenciam todos os arquivos MVC e Forms que construímos!

{$R *.res} // Vincula os recursos visuais nativos (como os ícones do App) do windows.

begin
  // 1. O Ponto de Entrada (Application Entry Point)
  Application.Initialize; // Prepara a aplicação para a plataforma Windows (configura ponteiros internos)
  Application.MainFormOnTaskbar := True; // Exibe o aplicativo bonitinho na Barra de Tarefas (Taskbar) do Windows ao invés de janelas invisíveis flutuantes.

  // 2. Interceptação da Tela de Login ANTES do Menu carregar!
  // Aqui quebramos o padrão Delphi de carregar "tudo de vez" por segurança.
  uFrmLogin.FrmLogin := TFrmLogin.Create(nil); // Cria o formulário de login na memória, sem ligá-lo forçosamente à "Application" global ainda.
  
  // 3. Verifica o Status da Identificação Visando Segurança
  if uFrmLogin.FrmLogin.ShowModal = mrOk then // ShowModal trava a tela no Login. Se o controller autenticar e devolver "mrOk" o fluxo é liberado.
  begin
    // 4. Se a senha e usuário conferem:
    Application.CreateForm(TFrmPrincipal, FrmPrincipal); // Cria o menu VCL PRINCIPAL apenas agora!
    
    // Passamos o usuário logado do Login para que permaneça escrito na barra inferior da página principal!
    FrmPrincipal.UsuarioLogado := uFrmLogin.FrmLogin.UsuarioLogadoNome;
    FrmPrincipal.ConfigurarStatus; // Função simples que pinta o nome e data no rodapé.
    
    uFrmLogin.FrmLogin.Free; // Libera da memória RAM a tela de Login definitivamente, tornando o sistema seguro e leve.
    Application.Run; // Agora sim, roda a VCL em loop infinito, esperando você usar os menus.
  end
  else
  begin
    // 4. Se o usuário falhar a senha múltiplas vezes ou fechar a janela no [X] do windows:
    uFrmLogin.FrmLogin.Free; // Remove da memória RAM
    Application.Terminate; // Encerra o App e libera processo (.exe) sumindo pro sistema operacional.
  end;
end.
```

### Fase 2: Autenticação MVC (Ao apertar o botão Logar)
Quando o sistema pausa em `ShowModal` no código acima, ele espera a execução no `uFrmLogin.pas`:

1. Usuário digita **admin/123** e aperta `btEnter`:
```delphi
// Em uFrmLogin.pas no btnSalvarClick (ou o botão confirmar):
if FController.Login(edtUsuario.Text, edtSenha.Text) then 
```
2. A View (`uFrmLogin`) perde a autonomia e manda os dados inseridos pelo usuário para o **Controller** (`uUsuarioController.pas`).
3. O `uUsuarioController` aplica o gerador de criptografia **Hash SHA256** na senha (`123` vira letras aleatórias indescritíveis).
4. O `uUsuarioController` envia a requisição final para o `TUsuarioDAO` e este roda a Query direto no MySQL para achar quem tem aquele `login` e validando se a senha no banco corresponde ao Hash verificado.
5. Sendo o login bem sucedido, a VCL recebe `ModalResult := mrOk;` e passamos para a Fase 3 (abaixo).

### Fase 3: Navegação nos Módulos e Cadastros (O Padrão Funcional)
A tela principal passa a gerenciar seus cliques. Vamos tomar como base abrir o Cadastro de Clientes (`mnuCadClientesClick`), que se repete em padrão mental para peças, serviços, fornecedores e etc.

```delphi
procedure TFrmPrincipal.mnuCadClientesClick(Sender: TObject);
begin
  // Sempre criamos telas "sob demanda". O sistema carrega mais rápido e economiza RAM!
  FrmCadCliente := TFrmCadCliente.Create(Self);
  try // Comando "Tente Executar"
    FrmCadCliente.ShowModal; // Mostra a tela de cadastro base por cima de tudo limitando o foco
  finally // Executado na finalização/saída e morte
    FrmCadCliente.Free; // Ao fechar a janela de clientes, todo lixo da grid apaga da Memória do Windows.
  end;
end;
```

### Fase 4: Gravando Dados via MVC (Em `uFrmCadCliente.pas`)
O fluxo é o mais limpo possível.

1. **Na Criação da Tela (`FormCreate`):** Instancia-se o `TClienteController` e já carrega um Refresh (`AtualizarGrid`) trazendo a listagem completa (via DAO Base) pelo MySQL para popular o `TStringGrid`.
2. **Ao clicar na Grid:** O Delphi detecta a `Linha`. Acionamos o Index - 1 dessa linha e varremos do objeto genérico carregado do banco de dados na `FListaClientes` populando os TEdit's da tela instantaneamente, sem travar o ponteiro do banco de dados. 
3. **Ao apertar SALVAR:**
```delphi
// Transferimos toda informação visual do TEdit (View) para orientações encapsuladas à Objeto (Model)
FClienteAtual.Nome := edtNome.Text;
FClienteAtual.CpfCnpj := edtCPF.Text;
...

// O Controller se questiona (Se o ID = 0, então é um novo cliente Inserido)... 
if FClienteAtual.ID = 0 then 
  if FController.Criar(FClienteAtual) then // Dispara INSERT INTO dinâmico no MySQL!
    ShowMessage('Salvo!');
else // Se ID tem número (já existe na grid), ele é uma edição.
  if FController.Atualizar(FClienteAtual) then // Varre com UPDATE com transação baseada.
    ShowMessage('Atualizado!');
```

✅ **Benefício desta Estrutura Construída:**
A **View (Formulário .pas / .dfm)** nunca sabe o que é MySQL ou conexões. O **Controller** intermedia para evitar bugs de conversão de dados. O **Model** é orientado a objetos (OOP) validando erros lógicos e retenções. E o **DAO (Base Genérico)** converte o OOP de volta para linguagem estruturada de banco de dados (SQL). Tudo flui sem engasgos ou "Dataset Access Violation"!
