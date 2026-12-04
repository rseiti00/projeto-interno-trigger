public class ProjetoInternoTriggerHandler {
    private static final Map<String, Integer> DIAS_POR_PRIORIDADE = new Map<String, Integer>{
        'Alta' => 3,
        'Média' => 7,
        'Baixa' => 15
    };
    private static final String ALERTA = 'Alerta: prioridade alterada para Alta.';

    public static void antesDeInserir(List<Projeto_Interno__c> projetos) {
        for (Projeto_Interno__c projeto : projetos) {
            if (String.isBlank(projeto.Status__c)) {
                projeto.Status__c = 'Novo';
            }
            if (projeto.Data_Limite__c == null && DIAS_POR_PRIORIDADE.containsKey(projeto.Prioridade__c)) {
                projeto.Data_Limite__c = Date.today().addDays(DIAS_POR_PRIORIDADE.get(projeto.Prioridade__c));
            }
        }
    }

    public static void antesDeAtualizar(
        List<Projeto_Interno__c> projetos,
        Map<Id, Projeto_Interno__c> projetosAnteriores
    ) {
        for (Projeto_Interno__c projeto : projetos) {
            Projeto_Interno__c anterior = projetosAnteriores.get(projeto.Id);
            if (
                projeto.Prioridade__c == 'Alta' &&
                anterior.Prioridade__c != 'Alta' &&
                projeto.Status__c != 'Concluído' &&
                projeto.Status__c != 'Cancelado'
            ) {
                String observacoes = String.isBlank(projeto.Observacoes__c)
                    ? ALERTA
                    : projeto.Observacoes__c + '\n' + ALERTA;
                projeto.Observacoes__c = observacoes.length() > Projeto_Interno__c.Observacoes__c.getDescribe().getLength()
                    ? ALERTA
                    : observacoes;
            }
        }
    }
}
