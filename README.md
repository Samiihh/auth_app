# AuthApp — autenticação com Flutter e Firebase

Projeto didático que demonstra autenticação por e-mail e senha com **Flutter** e **Firebase Authentication**. O aplicativo permite criar conta, entrar, acompanhar o estado da sessão, mostrar o usuário autenticado e sair.

> Este guia foi escrito para alunos iniciantes. Os nomes de classes e métodos são os mesmos usados no código.

## Conceitos praticados

- `StatelessWidget` e `StatefulWidget`;
- navegação com `Navigator`;
- entrada de dados com `TextEditingController`;
- reutilização de widgets;
- `Future`, `async` e `await`;
- `Stream` e `StreamBuilder`;
- autenticação com `firebase_auth`;
- tratamento de erros com `try`, `catch` e `finally`;
- uso seguro de `BuildContext` depois de uma operação assíncrona.

## Estrutura do projeto

```text
auth_app/
├── android/                    # Configurações nativas do Android
├── ios/                        # Configurações nativas do iOS
├── web/                        # Arquivos da versão Web
├── windows/, linux/, macos/    # Configurações das versões desktop
├── lib/                        # Código Dart principal
│   ├── main.dart               # Inicialização e escolha entre Login e Home
│   ├── firebase_options.dart   # Configuração gerada pelo FlutterFire CLI
│   ├── screen/
│   │   ├── login_screen.dart   # Formulário e ação de login
│   │   ├── cadastro_screen.dart# Formulário e ação de cadastro
│   │   └── home_screen.dart    # Área autenticada e logout
│   ├── services/
│   │   └── auth_service.dart   # Comunicação com o Firebase Authentication
│   └── widgets/
│       └── auth_text_field.dart# Campo de texto reutilizável
├── test/                       # Testes automatizados
├── pubspec.yaml                # Dependências e configurações do Flutter
├── firebase.json               # Configurações das ferramentas do Firebase
└── analysis_options.yaml       # Regras de análise do código Dart
```

Separar telas, serviços e widgets facilita encontrar, estudar, testar e modificar cada responsabilidade.

## Arquivos, classes e funções

### `lib/main.dart`

É o ponto de entrada do aplicativo.

#### `main()`

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AuthApp());
}
```

1. `WidgetsFlutterBinding.ensureInitialized()` prepara o Flutter para usar plugins antes da interface.
2. `Firebase.initializeApp(...)` conecta o app ao projeto Firebase da plataforma atual.
3. `await` espera a inicialização terminar.
4. `runApp(...)` inicia a árvore de widgets.

O retorno é `Future<void>` porque existe uma tarefa assíncrona e nenhum valor é devolvido.

#### `AuthApp`

Widget raiz que cria o `MaterialApp`, define o tema e usa `SessaoScreen` como tela inicial. É um `StatelessWidget` porque não guarda estado mutável próprio.

#### `SessaoScreen`

Funciona como um porteiro: observa a sessão e escolhe qual tela mostrar.

```dart
StreamBuilder<User?>(
  stream: AuthService().observarSessao(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (snapshot.data == null) {
      return const LoginScreen();
    }
    return const HomeScreen();
  },
)
```

`User?` significa que o valor pode ser um usuário ou `null`:

- `User`: existe uma pessoa autenticada; mostra `HomeScreen`;
- `null`: não existe sessão ativa; mostra `LoginScreen`.

O `StreamBuilder` reconstrói a interface quando o Firebase informa uma entrada ou uma saída. Enquanto aguarda o primeiro evento, mostra um indicador; se houver erro, mostra uma mensagem.

### `lib/services/auth_service.dart`

Centraliza o acesso ao Firebase. Assim, as telas cuidam da interface e o serviço cuida da autenticação.

#### `AuthService`

```dart
final FirebaseAuth _auth = FirebaseAuth.instance;
```

`FirebaseAuth.instance` fornece a instância de autenticação. O sublinhado indica que `_auth` é privado ao arquivo.

| Método | Retorno | Responsabilidade |
|---|---|---|
| `cadastrar(...)` | `Future<UserCredential>` | Cria conta com e-mail e senha. |
| `entrar(...)` | `Future<UserCredential>` | Autentica uma conta existente. |
| `observarSessao()` | `Stream<User?>` | Emite eventos quando a sessão muda. |
| `sair()` | `Future<void>` | Encerra a sessão atual. |

Exemplo real do login:

```dart
return await _auth.signInWithEmailAndPassword(
  email: email,
  password: senha,
);
```

Os parâmetros têm `required`: quem chama o método precisa informar e-mail e senha.

### `lib/screen/login_screen.dart`

Exibe o formulário de login e o acesso à tela de cadastro.

`LoginScreen` é um `StatefulWidget`: durante uma solicitação, o botão é desativado e mostra carregamento. Seu estado `_LoginScreenState` guarda:

- `_emailController` e `_senhaController`: leem os campos;
- `_authService`: solicita a autenticação;
- `_carregando`: indica uma tentativa em andamento.

#### `_entrar()`

1. Lê os campos e aplica `trim()` ao e-mail.
2. Impede envio de campos vazios.
3. Ativa o carregamento com `setState`.
4. Chama `AuthService.entrar(...)`.
5. Abre `HomeScreen` quando funciona.
6. Converte códigos do Firebase em mensagens compreensíveis.
7. Desativa o carregamento em `finally`.

```dart
if (email.isEmpty || senha.isEmpty) {
  _avisar('Informe e-mail e senha.');
  return;
}
```

O `return` encerra o método antes de enviar dados incompletos. `if (!mounted) return;` evita usar o `context` se a tela tiver sido removida durante o `await`.

#### `_avisar(String mensagem)` e `dispose()`

`_avisar` mostra um `SnackBar`. `dispose` libera os controladores quando a tela é destruída, evitando manter recursos sem necessidade.

### `lib/screen/cadastro_screen.dart`

Coleta e-mail, senha e confirmação. `CadastroScreen` também é um `StatefulWidget` para controlar o carregamento.

#### `_cadastrar()`

Primeiro faz validações locais:

```dart
if (email.isEmpty || senha.isEmpty || confirmacao.isEmpty) {
  _avisar('Preencha todos os campos.');
  return;
}

if (senha != confirmacao) {
  _avisar('As senhas não coincidem.');
  return;
}
```

Depois chama `AuthService.cadastrar(...)`. Se der certo, `Navigator.pop(context)` fecha o cadastro. `FirebaseAuthException` permite tratar casos como:

- `email-already-in-use`: e-mail já cadastrado;
- `invalid-email`: formato inválido;
- `weak-password`: senha considerada fraca.

Os três controladores são liberados em `dispose()`.

### `lib/screen/home_screen.dart`

É a área exibida para a pessoa autenticada.

```dart
final User? usuario = FirebaseAuth.instance.currentUser;
Text(usuario?.email ?? 'Email não disponivel.')
```

`?.` acessa `email` somente se `usuario` não for nulo. `??` usa um texto alternativo se o resultado for nulo.

#### `_sair()`

Desativa o botão, chama `AuthService.sair()` e trata falhas. Depois de `signOut()`, o fluxo observado por `SessaoScreen` emite `null`, então a interface volta ao login.

### `lib/widgets/auth_text_field.dart`

`AuthTextField` é um campo reutilizável que evita repetir a configuração de `TextField`.

- `controller`: permite ler e controlar o texto;
- `label`: identifica o campo;
- `obscureText`: oculta caracteres de senha; o padrão é `false`.

```dart
AuthTextField(
  controller: _senhaController,
  label: 'Senha',
  obscureText: true,
)
```

É um `StatelessWidget` porque suas propriedades não mudam internamente.

### `lib/firebase_options.dart`

Arquivo gerado pelo **FlutterFire CLI**. `DefaultFirebaseOptions.currentPlatform` escolhe a configuração de Web, Android, iOS, macOS ou Windows. Não o edite manualmente; reexecute a configuração do FlutterFire quando o projeto ou as plataformas mudarem.

As chaves de API desse arquivo identificam o cliente Firebase, mas **não são credenciais administrativas e não substituem regras de segurança**. Nunca adicione senhas, chaves privadas ou contas de serviço ao aplicativo ou repositório.

## Fluxo completo de autenticação

```text
Aplicativo inicia
       ↓
Firebase é inicializado
       ↓
SessaoScreen observa authStateChanges()
       ↓
┌───────────────────┬────────────────────┐
│ sessão é null     │ existe um User     │
│ LoginScreen       │ HomeScreen         │
└─────────┬─────────┴──────────┬─────────┘
          │                    │
   entrar ou cadastrar       sair()
          │                    │
          └──── Firebase Authentication ─┘
                         ↓
              Stream emite novo estado
                         ↓
             interface é reconstruída
```

### Login

1. A pessoa preenche e-mail e senha.
2. `_entrar()` valida os campos.
3. `AuthService.entrar()` chama o Firebase.
4. O Firebase devolve `UserCredential` ou lança uma exceção.
5. Em caso de sucesso, a Home é exibida.

### Cadastro

1. O botão **Criar conta** abre `CadastroScreen` com `Navigator.push`.
2. `_cadastrar()` valida os três campos.
3. `AuthService.cadastrar()` cria a conta.
4. A tela de cadastro é fechada.

Ao criar uma conta, o Firebase normalmente também autentica o novo usuário. `SessaoScreen` acompanha essa mudança global.

### Logout

1. A pessoa toca em **Sair**.
2. `_sair()` chama `AuthService.sair()`.
3. `signOut()` encerra a sessão.
4. `authStateChanges()` emite `null`.
5. `SessaoScreen` mostra `LoginScreen`.

## Conceitos importantes

### `Future`, `async` e `await`

Uma chamada ao Firebase leva tempo. `Future` representa um resultado futuro, `async` permite usar `await`, e `await` espera sem travar a interface.

### `Stream`

Um `Future` entrega um resultado principal; um `Stream` pode entregar vários eventos ao longo do tempo. Aqui, ele avisa quando alguém entra ou sai.

### `setState()`

Informa ao Flutter que um valor visual mudou:

```dart
setState(() => _carregando = true);
```

A tela é reconstruída para desativar o botão e mostrar progresso.

### `try`, `catch` e `finally`

- `try`: operação que pode falhar;
- `catch`: tratamento da falha;
- `finally`: restaura o carregamento, com sucesso ou erro.

## Pacotes e dependências do projeto

Uma dependência é um pacote de código pronto que adiciona funcionalidades ao aplicativo. No Flutter, declaramos essas dependências no arquivo `pubspec.yaml`, localizado na raiz do projeto.

| Pacote | Versão declarada | Para que serve neste projeto |
|---|---|---|
| [`firebase_core`](https://pub.dev/packages/firebase_core) | `^5.1.0` | Inicializa e conecta o aplicativo ao Firebase. |
| [`firebase_auth`](https://pub.dev/packages/firebase_auth) | `^7.0.1` | Cria contas, autentica usuários, observa sessões e realiza logout. |
| [`cupertino_icons`](https://pub.dev/packages/cupertino_icons) | `^1.0.8` | Disponibiliza ícones no estilo iOS; não é necessário para o fluxo de autenticação. |
| `flutter` | SDK | Fornece widgets, navegação e os recursos do framework. |
| `flutter_test` | SDK | Permite escrever e executar testes automatizados. |
| [`flutter_lints`](https://pub.dev/packages/flutter_lints) | `^6.0.0` | Fornece regras de análise para melhorar a qualidade do código. |

Os números acima correspondem ao `pubspec.yaml` deste repositório, não necessariamente às versões mais recentes. O símbolo `^` permite versões compatíveis; o arquivo `pubspec.lock` registra as versões efetivamente resolvidas.

### Se você baixou este projeto

Abra a pasta `auth_app` no VS Code. No terminal, confirme que está na pasta que contém `pubspec.yaml` e execute:

```bash
flutter pub get
```

Não é necessário adicionar os pacotes novamente, pois eles já estão declarados no projeto.

### Se você está criando um projeto do zero

Para adicionar os dois pacotes necessários à autenticação, execute:

```bash
flutter pub add firebase_core firebase_auth
```

O comando atualiza o `pubspec.yaml` e baixa as dependências. Instalar o pacote e importá-lo são ações diferentes. No código, usamos:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
```

O primeiro import permite chamar `Firebase.initializeApp()`. O segundo disponibiliza classes como `FirebaseAuth`, `User` e `FirebaseAuthException`.

## Configurando o Firebase do zero

O Firebase é uma plataforma do Google que oferece serviços para aplicativos. Neste projeto utilizamos somente o **Firebase Authentication**, responsável por autenticar pessoas via e-mail e senha.

> Para a aula, cada aluno deve utilizar seu próprio projeto Firebase ou o ambiente autorizado pela professora. Uma cópia deste repositório pode conter uma configuração de outro projeto; não utilize esse ambiente para criar contas sem autorização.

### 1. Criar um projeto no Firebase

1. Acesse o [Console do Firebase](https://console.firebase.google.com/) e entre com sua conta Google.
2. Escolha a opção para criar um projeto.
3. Defina um nome (por exemplo, `auth-app-aluno`).
4. Conclua a criação. Google Analytics não é necessário para esta atividade.

### 2. Instalar as ferramentas

As ferramentas de configuração são diferentes dos pacotes Dart usados pelo aplicativo:

- **Firebase CLI:** conecta o terminal à sua conta e aos seus projetos Firebase.
- **FlutterFire CLI:** registra as plataformas Flutter no projeto Firebase e gera os arquivos necessários.

Se estiver usando Node.js e npm, instale a Firebase CLI uma única vez:

```bash
npm install -g firebase-tools
firebase --version
firebase login
```

O último comando abre a autenticação da conta Google. Se você não possui Node.js, consulte as opções de instalação na [documentação da Firebase CLI](https://firebase.google.com/docs/cli?hl=pt-br).

Com Flutter e Dart já instalados, execute:

```bash
dart pub global activate flutterfire_cli
flutterfire --version
```

Se `flutterfire` não for reconhecido no Windows, confira se a pasta `%LOCALAPPDATA%\Pub\Cache\bin` está no PATH. Caso o cache personalizado esteja em outro local, use o caminho dele. Reabra o terminal após ajustar o PATH.

### 3. Vincular o aplicativo Flutter ao projeto Firebase

Dentro da pasta `auth_app`, execute:

```bash
flutter pub get
flutterfire configure
```

Selecione seu projeto Firebase e as plataformas que deseja usar (por exemplo, Android e Web). A ferramenta registra os aplicativos e gera `lib/firebase_options.dart` com as configurações correspondentes.

Não copie manualmente o arquivo de outro aluno nem altere suas chaves. Se trocar de projeto Firebase ou adicionar uma plataforma, execute a configuração novamente. Linux não está configurado neste repositório.

### 4. Habilitar o login por e-mail e senha

No Console do Firebase, abra o projeto que você acabou de configurar:

1. Abra **Authentication** (Autenticação), na seção de serviços de criação/Build.
2. Se necessário, clique em **Começar**.
3. Abra a seção de métodos de login (Sign-in method).
4. Selecione o provedor **E-mail/senha** e habilite a opção de e-mail e senha, não apenas o login por link.
5. Salve a configuração.

Sem esse passo, o app pode estar conectado ao Firebase, mas não terá permissão para usar o método de autenticação pretendido.

### 5. Entender a inicialização no código

No `lib/main.dart`, o código já faz a inicialização:

```dart
WidgetsFlutterBinding.ensureInitialized();
await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
runApp(const AuthApp());
```

Primeiro preparamos o Flutter, depois esperamos o Firebase ficar disponível e, finalmente, abrimos a interface. Não precisamos repetir `Firebase.initializeApp()` em cada tela.

### 6. Executar e testar a autenticação

Com um dispositivo, emulador ou navegador compatível disponível:

```bash
flutter devices
flutter run
```

Para testar no Chrome, se a plataforma Web tiver sido configurada:

```bash
flutter run -d chrome
```

Teste usando um e-mail de exemplo autorizado e uma senha exclusiva para a atividade. Faça um cadastro, confirme se a conta aparece em **Authentication > Users (Usuários)** no seu projeto Firebase, encerre a sessão e faça login novamente. Não utilize senhas pessoais.

### Se algo não funcionar

| Problema | O que verificar |
|---|---|
| Import do Firebase não reconhecido | Execute `flutter pub get` na raiz do projeto. |
| `firebase` ou `flutterfire` não reconhecido | Confira a instalação da ferramenta e o PATH. |
| Erro de configuração ou inicialização | Confira se `flutterfire configure` foi executado para o projeto e plataforma corretos. |
| `operation-not-allowed` | Verifique se o provedor e-mail/senha está habilitado. |
| Erro ao cadastrar uma conta | Confira a validade do e-mail, a senha, a conexão e se o e-mail já foi cadastrado. |

Referências oficiais para estudar mais:

- [Configurar o Firebase no Flutter](https://firebase.google.com/docs/flutter/setup?hl=pt-br)
- [Autenticação com e-mail e senha no Flutter](https://firebase.google.com/docs/auth/flutter/password-auth?hl=pt-br)

## Como executar e verificar o projeto

Após instalar as dependências e configurar seu próprio Firebase, use `flutter run` para abrir o aplicativo.

Verificações úteis:

```bash
flutter analyze
flutter test
```

## Limitações atuais

- O projeto é didático e usa apenas e-mail e senha.
- A validação local cobre campos vazios e confirmação; outras regras ficam com o Firebase.
- Não há recuperação de senha, verificação de e-mail, perfil, banco de dados ou permissões.
- Linux não está configurado em `firebase_options.dart`.
- O login abre a Home diretamente, enquanto `SessaoScreen` também observa a sessão. O fluxo funciona, mas um app maior normalmente escolheria uma única fonte de navegação.
- O teste padrão em `test/widget_test.dart` pode precisar ser adaptado para inicializar Firebase.

## Segurança

- Não publique contas de serviço, chaves privadas ou senhas.
- Não armazene senhas em arquivos, logs ou variáveis permanentes.
- Revise provedores, regras e configurações Firebase antes de publicar um app real.
- Use projetos Firebase separados quando houver ambientes de desenvolvimento e produção.

## Perguntas para estudo

1. Por que `LoginScreen` precisa ser um `StatefulWidget`?
2. Qual é a diferença entre `Future<UserCredential>` e `Stream<User?>`?
3. Por que os controladores são liberados em `dispose()`?
4. Onde cada código de erro do Firebase é tratado?
5. Como adicionar recuperação de senha mantendo a separação entre tela e serviço?
