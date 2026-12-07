# Análise do relatório do Mt. Acnarf (CyclePhotos 0.3.1, teste de 07/12/2026)

Origem: `relatorio_completo.html` (enviado no privado do Telegram, 14:46).
Tipo: teste automático (monkey) + análise escrita por IA. Aparelho: SM-A256E, Android 16.
Resultado geral: 0 crashes, 0 ANRs, abertura 905 ms, memória 242,5 MB.

Situação: **só análise. Nada foi alterado no código.** Cada item abaixo diz o que o código mostra e o que propomos.
Legenda: **FAZER** = é defeito nosso · **VERIFICAR** = preciso ver no celular antes · **NÃO FAZER** = não é nosso ou é decisão de projeto.

| # | Apontamento | Veredito | O que fazemos |
|---|---|---|---|
| 1 | Permissão: o banner não muda ao voltar das configurações | VERIFICAR | O código já relê ao voltar (`didChangeAppLifecycleState` em `lib/main.dart`). No teste automático a permissão não mudou, então o banner igual é esperado. Testar no A31: liberar todas e voltar. |
| 2 | Falta explicar antes de abrir as configurações | FAZER (pequeno) | Trocar o texto do banner por algo como "Para ver todas as fotos: Configurações > Permissões > Fotos > Permitir tudo". |
| 3 | "Nenhuma permissão" nas configurações, mas o app mostra fotos | NÃO FAZER | É o jeito do Android 14+ mostrar o acesso parcial. O banner já explica. |
| 4 | Capa de "Recent" igual à de "WhatsApp Images" | NÃO FAZER | "Recent" é o álbum que junta tudo, e a capa é a foto mais recente. Aceitar. |
| 5 | Últimos álbuns cortados pelo rodapé e pelo anúncio | VERIFICAR | O rodapé e o anúncio ficam fora da lista (`bottomNavigationBar`), então a lista rola inteira. O print provavelmente pegou a rolagem no meio. Testar no A31 com muitos álbuns. |
| 6 | "1 itens" | FAZER | Erro nosso (`lib/main.dart`, linha 301). Usar "1 item" / "N itens". |
| 7 | Nomes em inglês (Recent, Pictures, WhatsApp Images) | FAZER (só "Recent") | "Recent" vem da biblioteca e dá para trocar por "Recentes". "Pictures" e "WhatsApp Images" são nomes reais de pastas do Android e ficam como estão. |
| 8 | Anúncio colado no rodapé; "INSTALAR" chama atenção | NÃO FAZER | É o banner padrão dos nossos apps e quem escolhe o anúncio é o Google. Não mexer. |
| 9 | Tirar a versão do rodapé | NÃO FAZER | A versão aparece nos prints dos testes e ajuda a conferir qual versão cada pessoa testou. |
| 10 | Tela "1 de 1 · 27 KB" e miniatura pequena | NÃO FAZER | É a nossa tela do visualizador e o tamanho aparece de propósito. Sem defeito. |
| 11 | Lista de apps vazia ao compartilhar; aba "Trabalho" | NÃO FAZER | É a folha de compartilhar do Android (`com.android.intentresolver`), não do nosso app. |
| 12 | Fundo preto do visualizador cortado nas laterais | NÃO FAZER | Efeito do sistema atrás da folha de compartilhar. |
| 13 | Borda verde-limão "depois do estresse" | NÃO FAZER | Parece efeito do sistema ou do teste. Só reavaliar se aparecer em outro aparelho. |
| 14 | Botão "WebView" sem descrição e áreas de toque pequenas | NÃO FAZER | São do banner do Google. Não controlamos. |
| 15 | Onboarding curto | NÃO FAZER (por enquanto) | É sugestão de gosto. O app tem poucos botões. Decidir depois dos testes. |
| 16 | Indicador de carregamento no compartilhar | NÃO FAZER | Parte do Android. |

## Resumo

- **Fazer agora (pequeno, sem risco):** itens 6, 7 (só "Recent") e 2.
- **Testar no A31 antes de decidir:** itens 1 e 5.
- **Não fazer:** o resto (do Android, do anúncio ou decisão nossa).

## Proposta de versão
v0.3.2 com os 3 ajustes pequenos, depois da conferência dos itens 1 e 5 no A31 (com o Gil em casa).
Não publicar nem mandar ao Google sem o OK do Gil.

## Quem decide
Gil: aprovar a lista acima. O que não for aprovado, não mexo.
