# Projeto Interno — Salesforce

Projeto Salesforce DX com o objeto `Projeto_Interno__c`, sua trigger e testes Apex. O repositório também contém exercícios Salesforce independentes.

## Regras

- Na criação, o handler define `Novo` para status vazio. A configuração atual torna `Status__c` obrigatório e a interface Lightning exige seleção explícita: uma tentativa com o campo vazio foi bloqueada. O preenchimento por API de dados ainda não foi validado.
- Sem data limite, as prioridades Alta, Média e Baixa recebem, respectivamente, 3, 7 e 15 dias corridos a partir de `Date.today()`. Uma data informada é preservada; a validação de viradas e fuso permanece pendente (CT-18).
- Ao mudar a prioridade para Alta em projeto não concluído ou cancelado, é acrescentado um alerta às observações. Se a concatenação exceder o tamanho do campo, o alerta substitui o texto anterior. Uma nova transição para Alta adiciona outro alerta quando couber; uma edição mantendo Alta não adiciona.

## Preparação e testes

Instale o [Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli) e autentique uma org de desenvolvimento ou homologação:

```powershell
sf org login web --alias minha-org
sf apex run test --target-org minha-org --class-names ProjetoInternoTriggerTest --result-format human --code-coverage --wait 10
```

O comando executa os testes da versão já implantada na org; ele não implanta os arquivos locais. A classe local cobre criação em lote, atualização de prioridade, status, preservação da data manual para cada prioridade e limite das observações. Cobertura de código não substitui testes dos canais e cenários pendentes.

## Estrutura e documentação

- `force-app/main/default/objects/Projeto_Interno__c`: objeto e campos.
- `force-app/main/default/triggers/ProjetoInternoTrigger.trigger`: delegação à classe handler.
- `force-app/main/default/classes/ProjetoInternoTriggerHandler.cls` e `ProjetoInternoTriggerTest.cls`: regras e testes.
- [Relatório da Sprint 1](reports/qa-sprint-1-projeto-interno.html) e [relatório da Sprint 2](reports/qa-sprint-2-projeto-interno.html): cenários, evidências e pendências.

O diretório `force-app` inclui outros exercícios; revise os componentes e as dependências antes de qualquer implantação. Não versione credenciais, configurações locais da org ou arquivos de ambiente.
