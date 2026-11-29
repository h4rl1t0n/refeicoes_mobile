# Cozinha e planejamento

## Preparo guiado

Na receita, use **Iniciar preparo guiado**. O app busca os passos atuais da API,
mostra um por vez com texto maior e permite navegar e marcar cada passo.
O progresso é salvo neste aparelho por conta e receita, usando os IDs dos passos;
passos removidos deixam de contar. O botão de reiniciar limpa as marcações.
O Android mantém a tela ligada enquanto a página de preparo está em primeiro
plano. Ao sair da página ou mandar o app para segundo plano, libera a tela.

## Temporizadores no Android

Crie um temporizador a partir de um passo ou pelo menu de cozinha na tela inicial.
Defina nome, minutos e segundos (entre 1 segundo e 24 horas). Podem existir até
10 temporizadores, inclusive concluídos; remova os antigos para liberar espaço.

O término é salvo como data/hora absoluta e os avisos são agendados no Android.
O relógio recalcula o tempo restante ao retornar ao app; não depende de manter
um Timer Dart executando em segundo plano. O aviso usa o canal Temporizadores,
separado dos avisos do chat, e ao tocar abre a lista de temporizadores.

O Android solicita permissão de notificações e acesso a alarmes exatos. Caso
alarmes exatos não sejam permitidos, o aviso é agendado de forma aproximada e a
tela informa a possibilidade de atraso. Ao voltar das configurações, os avisos
pendentes são reagendados segundo a permissão atual. As restrições do Android,
como forçar a parada ou revogar permissões, podem impedir o aviso.

Os temporizadores pertencem à conta neste aparelho. Sair da conta cancela seus
avisos; ao voltar, os futuros são restaurados. Reabrir o app não dispara avisos
antigos já vencidos. O receptor de boot também restaura os agendamentos Android.
Não foi adicionada configuração de notificações ou tela ligada para iOS.

## Cardápio semanal

Abra **Organizar e cozinhar → Cardápio semanal** na tela inicial. Escolha semana,
dia e receita para café da manhã, almoço, lanche ou jantar, informando porções.
O cardápio é privado da conta e salvo na API.

**Gerar compras da semana** adiciona somente as refeições pendentes. Receitas
repetidas têm suas porções somadas e usam a consolidação de ingredientes já
existente. Tocar novamente não duplica os ingredientes. Alterar receita ou
porções torna aquela refeição pendente novamente; remover ou alterar o cardápio
não apaga ingredientes adicionados anteriormente à lista de compras.

Reinicie a API para criar a tabela `cardapio_item`. Os endpoints autenticados são
GET e PUT `/api/cardapio`, DELETE `/api/cardapio/{id}` e POST
`/api/cardapio/compras`. A semana começa na segunda-feira. A geração usa a mesma
transação e o bloqueio de usuário da lista de compras para evitar duplicação.

## Verificação no aparelho

Recompile completamente o Android para registrar o canal nativo e os receptores.
Confira a tela ligada no preparo, o retorno após bloquear/desbloquear e o
progresso após reabrir a receita. Crie um aviso curto, saia da página, envie o
app para segundo plano e confira o aviso e sua abertura. Teste cancelar, sair da
conta e restaurar um aviso futuro ao entrar novamente.
No cardápio, repita uma receita em dois dias com porções diferentes e confira
as quantidades da lista. Gere novamente e confirme que nada foi duplicado.
