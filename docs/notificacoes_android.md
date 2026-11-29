# Notificações no Android

O Firebase é inicializado somente no Android. As opções em
`lib/firebase_options.dart` correspondem a `android/app/google-services.json`.
`firebase.json` registra esse mapeamento para as ferramentas FlutterFire.
Ao trocar de projeto, execute `flutterfire configure --platforms=android`.

## Teste no dispositivo

1. Compile e reinstale o app; hot reload não instala os plugins nativos.
2. Entre na conta e aceite a permissão de notificações.
3. Abra **Minha conta → Notificações → Copiar identificador de teste**.
4. No Firebase Console, abra Cloud Messaging e envie uma mensagem de teste
   para esse identificador de instalação (FID) com título e texto.
5. Confira o aviso com o app aberto e depois em segundo plano.
6. Toque no aviso com o app em segundo plano e após encerrá-lo normalmente.

Use um dispositivo com Google Play Services ou emulador com Google Play.
Se negou a permissão permanentemente, habilite-a nas configurações do Android.
Após forçar a parada do app nas configurações, abra-o antes de testar.

## Contrato com a API

Enviar FCM com `notification` (título e texto) e os seguintes campos em `data`:

```json
{
  "tipo": "mensagem",
  "conversaId": "123",
  "usuarioId": "2"
}
```

Os valores de `data` devem ser strings. A conversa precisa existir e pertencer ao
usuário autenticado. O app consulta a API antes de abri-la. Sem `conversaId`, tocar
no aviso apenas abre o app. Incluir sempre `usuarioId` em mensagens do chat para
descartar ações destinadas a outra conta.

Usar o canal Android `mensagens` e o ícone `ic_notificacao`. O FCM exibe mensagens
com `notification` em segundo plano; em primeiro plano o app usa
flutter_local_notifications. Mensagens somente com `data` não geram aviso visual.

O token é obtido após autenticação, atualizado quando o FCM o renova e excluído
ao sair ou trocar de conta. A inicialização automática de tokens fica desativada.
O app registra o token em `PUT /api/notificacoes/dispositivo` com o Bearer da
sessão e remove o vínculo com `DELETE` no mesmo endpoint quando necessário.
O logout também remove o dispositivo no banco por meio da sessão da API.
As falhas de registro são mostradas na tela de notificações e uma nova tentativa
é feita ao retornar ao app ou atualizar nessa tela.

O servidor precisa de `FIREBASE_PUSH_ENABLED=true` e da credencial Firebase Admin
para enviar os avisos. Consulte `refeicoes_api/docs/notificacoes_android.md` no
projeto da API para configurar e testar com duas contas.
O arquivo privado da conta de serviço deve ficar somente no servidor.

Desde firebase_messaging 17, o cadastro usa `register()` e recebe o FID em
`onRegistered`; o descadastro usa `unregister()` e `onUnregistered`. A API recebe
`{"token":"FID","tipoAlvo":"FID"}` e envia pelo destino `fid` no Firebase Admin.
