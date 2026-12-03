# 🔐 AuthApp — Autenticação e tarefas com Flutter

O AuthApp é um aplicativo para estudar como conectar o Flutter ao Firebase. Nele, você pode criar uma conta com e-mail e senha, entrar em uma área privada e acompanhar suas tarefas em uma lista que se atualiza em tempo real.

> 📌 Use um projeto Firebase próprio para experimentar o fluxo de cadastro, login e tarefas.

---

## 🌱 Evolução do projeto

O AuthApp foi desenvolvido em duas etapas, cada uma em sua própria branch.

| Branch | O que foi desenvolvido |
| --- | --- |
| [`main`](https://github.com/Samiihh/auth_app/tree/main) | Primeira etapa, com um fluxo simples de autenticação. Você pode criar uma conta, entrar com e-mail e senha, ver o e-mail na tela do usuário e sair. |
| [`aula2`](https://github.com/Samiihh/auth_app/tree/aula2) | Segunda etapa, que reaproveita o fluxo de autenticação, organiza a seleção da tela inicial no widget `AuthGate` e adiciona uma área privada e o gerenciamento de tarefas com Cloud Firestore. |

Comece pela `main` para acompanhar o fluxo de autenticação. Depois, explore a `aula2` para ver como a sessão identifica o usuário e como suas tarefas são criadas, listadas, editadas e excluídas.

As funcionalidades, a estrutura e a configuração do Firestore apresentadas neste README correspondem à branch `aula2`. Para executar a versão inicial, selecione a `main` e siga os passos de configuração do Flutter e do Firebase Authentication.

## 🎯 Objetivos de aprendizagem

- Inicializar o Firebase antes de abrir a interface.
- Validar formulários e lidar com operações assíncronas.
- Observar mudanças de sessão com `authStateChanges()`.
- Entender como o `StreamBuilder` reage a eventos de autenticação e do banco.
- Implementar as quatro operações do CRUD de tarefas.
- Usar o UID da conta para organizar os dados e restringir o acesso no Firestore.

## 🛠️ Tecnologias utilizadas

O app usa Flutter e Dart, com componentes Material 3. As versões abaixo são as restrições declaradas no [pubspec.yaml](pubspec.yaml).

| Dependência | Versão | Papel no projeto |
| --- | --- | --- |
| `flutter` | SDK | Interface, navegação e formulários |
| `cupertino_icons` | `^1.0.8` | Pacote de ícones no estilo iOS |
| `firebase_core` | `^5.1.0` | Inicializa o Firebase com a configuração da plataforma |
| `firebase_auth` | `^7.0.1` | Cadastro, login, logout e observação da sessão |
| `cloud_firestore` | `^7.2.0` | Armazena as tarefas e envia atualizações da lista |
| `flutter_test` | SDK | Ferramentas para testes de widgets |
| `flutter_lints` | `^6.0.0` | Regras de análise estática |

Ao clonar o projeto, execute `flutter pub get` para baixar as dependências. Em um projeto Flutter novo, os três plugins do Firebase podem ser adicionados com:

```bash
flutter pub add firebase_core firebase_auth cloud_firestore
```

O [package.json](package.json) também declara o pacote JavaScript `firebase` (`^13.2.0`). O fluxo documentado aqui usa os plugins do Flutter e funciona sem executar `npm install` no repositório.

## 📱 Funcionalidades

| Tela | O que você pode fazer |
| --- | --- |
| Login | Entrar com e-mail e senha ou abrir o cadastro |
| Cadastro | Criar uma conta com e-mail e senha |
| Home | Ver o e-mail da sessão, abrir a área privada ou a lista de tarefas e sair da conta |
| Área privada | Conferir a mensagem de acesso e o e-mail da conta |
| Minhas Tarefas | Acompanhar a lista, abrir uma tarefa para edição ou excluí-la após confirmar |
| Nova tarefa / Editar tarefa | Informar título e descrição. Na edição, também é possível alterar a conclusão |

## 🗂️ Estrutura do projeto

```text
auth_app/
├── lib/
│   ├── main.dart                 → Inicialização do Firebase e da interface
│   ├── firebase_options.dart     → Configuração gerada pelo FlutterFire
│   ├── models/
│   │   └── tarefa.dart           → Modelo e leitura dos documentos
│   ├── screen/
│   │   ├── login_screen.dart
│   │   ├── cadastro_screen.dart
│   │   ├── home_screen.dart
│   │   ├── area_privada_screen.dart
│   │   ├── tarefas_screen.dart
│   │   └── tarefa_form_screen.dart
│   ├── services/
│   │   ├── auth_service.dart     → Operações de autenticação
│   │   └── tarefa_service.dart   → Operações no Firestore
│   └── widgets/
│       ├── auth_gate.dart        → Escolha da tela inicial conforme a sessão
│       └── auth_text_field.dart  → Campo reutilizável dos formulários
├── test/
│   └── widget_test.dart          → Teste do modelo inicial do Flutter
├── firebase.json                 → Metadados da configuração FlutterFire
└── pubspec.yaml                  → Dependências e versão do SDK
```

## 📚 Roteiro de estudo

### 1. Onde o aplicativo começa?

Em [main.dart](lib/main.dart), `WidgetsFlutterBinding.ensureInitialized()` prepara o Flutter para usar os plugins. O `await Firebase.initializeApp(...)` aguarda a conexão com a configuração da plataforma antes de chamar `runApp()`. O widget `AuthApp` monta o `MaterialApp` e usa `AuthGate` como tela inicial.

### 2. Como o app sabe quem está conectado?

O [AuthService](lib/services/auth_service.dart) centraliza as chamadas ao Firebase Authentication. O [AuthGate](lib/widgets/auth_gate.dart) recebe um `Stream<User?>` e mostra um indicador enquanto aguarda o primeiro evento. Com uma sessão ativa, ele apresenta a Home. Quando o valor recebido é `null`, apresenta o login.

Para investigar, acompanhe o valor emitido quando você cria uma conta ou encerra a sessão.

### 3. Como a lista recebe as alterações?

O [TarefaService](lib/services/tarefa_service.dart) usa o UID da sessão para selecionar a subcoleção `tarefas`. O método `snapshots()` emite os documentos da coleção conforme eles mudam. Cada documento vira um objeto [Tarefa](lib/models/tarefa.dart), e o `StreamBuilder` de [Minhas Tarefas](lib/screen/tarefas_screen.dart) atualiza a interface.

| Operação | O que acontece |
| --- | --- |
| Criar | Adiciona um documento com título, descrição, status pendente e data do servidor |
| Ler | Observa os documentos da subcoleção do usuário |
| Atualizar | Altera os campos do documento identificado pelo ID e preserva a data de criação |
| Excluir | Remove o documento depois da confirmação na tela |

### 4. Onde cada tarefa é salva?

```text
users/{uid}/tarefas/{tarefaId}
```

| Campo | Tipo | Uso |
| --- | --- | --- |
| ID do documento | `String` | Identifica a tarefa na edição e na exclusão |
| `titulo` | `String` | Título obrigatório |
| `descicao` / `descricao` | `String` | O cadastro e a leitura usam `descicao`. A edição grava em `descricao` |
| `concluida` | `bool` | Começa como `false` e pode ser alterado na edição |
| `criadoEm` | `Timestamp` | Data de criação atribuída pelo servidor e convertida para `DateTime?` no modelo |

> 💡 Na versão atual, a lista continua exibindo a descrição original após a edição, pois lê o campo `descicao`.

## ▶️ Executando o projeto

### 1. Prepare o ambiente

Você vai precisar do Git, do Flutter com um Dart compatível com `^3.13.4` e das ferramentas da plataforma em que pretende executar o app. O [pubspec.lock](pubspec.lock) também indica Flutter `>=3.44.0`. Para os exemplos abaixo, use o Chrome ou um dispositivo Android preparado. A configuração atual do Firebase inclui Web, Android, iOS, macOS e Windows. No Linux, `DefaultFirebaseOptions.currentPlatform` lança um erro de plataforma sem configuração.

```bash
git clone https://github.com/Samiihh/auth_app.git
cd auth_app
git switch aula2
flutter doctor
flutter pub get
```

### 2. Configure o Firebase

1. Crie ou selecione um projeto no [Firebase Console](https://console.firebase.google.com/).
2. Em **Authentication → Método de login**, habilite **E-mail/senha**.
3. Em **Cloud Firestore**, crie o banco padrão e configure as regras da próxima seção.
4. Instale a [Firebase CLI](https://firebase.google.com/docs/cli#install_the_firebase_cli) e execute os comandos abaixo na raiz do repositório. Entre com a conta que tem acesso ao projeto Firebase e selecione esse projeto no assistente. Para rodar no Chrome, selecione **Web**. Para rodar no Android, selecione **Android**.

```bash
firebase login
dart pub global activate flutterfire_cli
flutterfire configure
```

O FlutterFire gera ou atualiza `lib/firebase_options.dart` para as plataformas selecionadas. Para Android, confira também se `android/app/google-services.json` corresponde ao mesmo projeto Firebase e ao `applicationId` em [build.gradle.kts](android/app/build.gradle.kts). [Guia oficial de configuração](https://firebase.google.com/docs/flutter/setup)

O trecho abaixo, de [main.dart](lib/main.dart), conecta o app ao projeto antes de abrir a interface. `DefaultFirebaseOptions.currentPlatform` escolhe as opções geradas para a plataforma em execução. A partir daí, `FirebaseAuth.instance` e `FirebaseFirestore.instance` usam o projeto inicializado.

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const AuthApp());
}
```

> 📌 Para um repositório de estudo, faz sentido gerar a configuração localmente para que cada pessoa use seu próprio projeto. Os arquivos `firebase_options.dart` e `google-services.json` contêm identificadores públicos do cliente. O acesso às tarefas é controlado pelas regras do Firestore. [Configuração de projetos Firebase](https://firebase.google.com/docs/projects/learn-more)

### 3. Publique as regras do Firestore

Em um projeto de estudo dedicado ao app, você pode publicar este exemplo na aba **Regras** do Cloud Firestore. A regra permite ler e gravar tarefas quando o UID da sessão corresponde ao UID no caminho do documento. [Condições nas regras do Firestore](https://firebase.google.com/docs/firestore/security/rules-conditions)

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid}/tarefas/{tarefaId} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

### 4. Abra o aplicativo

```bash
flutter devices
flutter run -d chrome
```

Para rodar no Android, inicie um emulador ou conecte um aparelho e execute `flutter run -d <id-do-dispositivo>`, usando o ID listado por `flutter devices`.

## 🧪 Verificação manual

1. Abra o app, crie uma conta e confira o e-mail na Home e na área privada.
2. Em **Minhas Tarefas**, crie uma tarefa com título e descrição. Confira se ela aparece na lista.
3. Abra a tarefa, altere o título e marque-a como concluída. Salve e confira as mudanças.
4. Exclua a tarefa e confirme a ação. A lista deve refletir a exclusão.
5. Saia da conta e teste o login. Para verificar a separação dos dados, crie uma tarefa com uma conta e abra a lista com outra.

O arquivo [widget_test.dart](test/widget_test.dart) ainda contém o teste de contador do projeto inicial e referencia `MyApp`. A classe raiz atual é `AuthApp`. Esse teste precisa ser atualizado para que `flutter test` possa verificar o aplicativo.

## 👩‍💻 Autoria

Desenvolvido por [Samira](https://github.com/Samiihh).
