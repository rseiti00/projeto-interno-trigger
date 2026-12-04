@IsTest
private class ProjetoInternoTriggerTest {
    private static final String ALERTA = 'Alerta: prioridade alterada para Alta.';

    @IsTest
    static void preencheCamposNaCriacaoEmLote() {
        List<String> prioridades = new List<String>{ 'Alta', 'Média', 'Baixa' };
        Map<String, Integer> diasPorPrioridade = new Map<String, Integer>{ 'Alta' => 3, 'Média' => 7, 'Baixa' => 15 };
        Date dataManual = Date.today().addDays(30);
        List<Projeto_Interno__c> projetos = new List<Projeto_Interno__c>();
        for (Integer i = 0; i < 200; i++) {
            projetos.add(new Projeto_Interno__c(
                Name = 'Projeto ' + i,
                Prioridade__c = prioridades[Math.mod(i, 3)],
                Status__c = Math.mod(i, 2) == 0 ? null : 'Em Andamento',
                Data_Limite__c = Math.mod(i, 4) == 0 ? dataManual : null
            ));
        }

        Test.startTest();
        insert projetos;
        Test.stopTest();

        Map<Id, Projeto_Interno__c> salvos = new Map<Id, Projeto_Interno__c>([
            SELECT Status__c, Prioridade__c, Data_Limite__c
            FROM Projeto_Interno__c
            WHERE Id IN :projetos
        ]);
        for (Integer i = 0; i < projetos.size(); i++) {
            Projeto_Interno__c salvo = salvos.get(projetos[i].Id);
            System.assertEquals(
                Math.mod(i, 2) == 0 ? 'Novo' : 'Em Andamento',
                salvo.Status__c,
                'Status incorreto para o projeto ' + i
            );
            System.assertEquals(
                Math.mod(i, 4) == 0 ? dataManual : Date.today().addDays(diasPorPrioridade.get(prioridades[Math.mod(i, 3)])),
                salvo.Data_Limite__c,
                'Data incorreta para o projeto ' + i + ', prioridade ' + prioridades[Math.mod(i, 3)]
            );
        }
    }

    @IsTest
    static void preservaDataManualParaCadaPrioridade() {
        Date dataManual = Date.today().addDays(30);
        List<Projeto_Interno__c> projetos = new List<Projeto_Interno__c>();
        for (String prioridade : new List<String>{ 'Alta', 'Média', 'Baixa' }) {
            projetos.add(new Projeto_Interno__c(
                Name = 'Data manual ' + prioridade,
                Prioridade__c = prioridade,
                Status__c = 'Novo',
                Data_Limite__c = dataManual
            ));
        }

        Test.startTest();
        insert projetos;
        Test.stopTest();

        Map<Id, Projeto_Interno__c> salvos = new Map<Id, Projeto_Interno__c>([
            SELECT Data_Limite__c FROM Projeto_Interno__c WHERE Id IN :projetos
        ]);
        for (Projeto_Interno__c projeto : projetos) {
            System.assertEquals(
                dataManual,
                salvos.get(projeto.Id).Data_Limite__c,
                'Data manual deve ser preservada para prioridade ' + projeto.Prioridade__c
            );
        }
    }

    @IsTest
    static void alertaSomenteNaMudancaParaAltaEmProjetosAbertos() {
        Date dataManual = Date.today().addDays(30);
        List<Projeto_Interno__c> projetos = new List<Projeto_Interno__c>{
            new Projeto_Interno__c(Name = 'Novo', Prioridade__c = 'Baixa', Status__c = 'Novo', Data_Limite__c = dataManual),
            new Projeto_Interno__c(Name = 'Em andamento', Prioridade__c = 'Média', Status__c = 'Em Andamento', Data_Limite__c = dataManual, Observacoes__c = 'Observação existente'),
            new Projeto_Interno__c(Name = 'Concluído', Prioridade__c = 'Baixa', Status__c = 'Concluído', Observacoes__c = 'Concluído'),
            new Projeto_Interno__c(Name = 'Cancelado', Prioridade__c = 'Baixa', Status__c = 'Cancelado'),
            new Projeto_Interno__c(Name = 'Já era alta', Prioridade__c = 'Alta', Status__c = 'Novo'),
            new Projeto_Interno__c(Name = 'Outra mudança', Prioridade__c = 'Baixa', Status__c = 'Novo')
        };
        insert projetos;
        for (Integer i = 0; i < 4; i++) {
            projetos[i].Prioridade__c = 'Alta';
        }
        projetos[5].Prioridade__c = 'Média';

        Test.startTest();
        update projetos;
        Map<Id, Projeto_Interno__c> salvos = new Map<Id, Projeto_Interno__c>([
            SELECT Observacoes__c, Data_Limite__c FROM Projeto_Interno__c WHERE Id IN :projetos
        ]);
        Projeto_Interno__c edicao = salvos.get(projetos[0].Id);
        edicao.Name = 'Edição posterior';
        update edicao;
        Test.stopTest();

        System.assertEquals(ALERTA, salvos.get(projetos[0].Id).Observacoes__c, 'Baixa para Alta deve gerar alerta');
        System.assertEquals('Observação existente\n' + ALERTA, salvos.get(projetos[1].Id).Observacoes__c, 'Média para Alta deve preservar observações e gerar alerta');
        System.assertEquals('Concluído', salvos.get(projetos[2].Id).Observacoes__c, 'Projeto concluído não deve receber alerta');
        System.assertEquals(null, salvos.get(projetos[3].Id).Observacoes__c, 'Projeto cancelado não deve receber alerta');
        System.assertEquals(null, salvos.get(projetos[4].Id).Observacoes__c, 'Prioridade já Alta não deve gerar alerta');
        System.assertEquals(null, salvos.get(projetos[5].Id).Observacoes__c, 'Mudança para Média não deve gerar alerta');
        System.assertEquals(dataManual, salvos.get(projetos[0].Id).Data_Limite__c, 'Baixa para Alta deve preservar a data manual');
        System.assertEquals(dataManual, salvos.get(projetos[1].Id).Data_Limite__c, 'Média para Alta deve preservar a data manual');

        Projeto_Interno__c atualizado = [
            SELECT Observacoes__c FROM Projeto_Interno__c WHERE Id = :projetos[0].Id
        ];
        System.assertEquals(ALERTA, atualizado.Observacoes__c, 'Edição posterior mantendo Alta não deve duplicar o alerta');
    }

    @IsTest
    static void consideraStatusNovoNaMesmaAtualizacao() {
        List<Projeto_Interno__c> projetos = new List<Projeto_Interno__c>{
            new Projeto_Interno__c(Name = 'Encerrado', Prioridade__c = 'Baixa', Status__c = 'Novo'),
            new Projeto_Interno__c(Name = 'Reaberto', Prioridade__c = 'Baixa', Status__c = 'Concluído')
        };
        insert projetos;
        projetos[0].Prioridade__c = 'Alta';
        projetos[0].Status__c = 'Concluído';
        projetos[1].Prioridade__c = 'Alta';
        projetos[1].Status__c = 'Em Andamento';

        Test.startTest();
        update projetos;
        Test.stopTest();

        Map<Id, Projeto_Interno__c> salvos = new Map<Id, Projeto_Interno__c>([
            SELECT Observacoes__c FROM Projeto_Interno__c WHERE Id IN :projetos
        ]);
        System.assertEquals(null, salvos.get(projetos[0].Id).Observacoes__c, 'Projeto encerrado na atualização não deve receber alerta');
        System.assertEquals(ALERTA, salvos.get(projetos[1].Id).Observacoes__c, 'Projeto reaberto na atualização deve receber alerta');
    }

    @IsTest
    static void alertaNaAtualizacaoDeDuzentosProjetos() {
        List<Projeto_Interno__c> projetos = new List<Projeto_Interno__c>();
        for (Integer i = 0; i < 200; i++) {
            projetos.add(new Projeto_Interno__c(
                Name = 'Projeto ' + i,
                Prioridade__c = 'Baixa',
                Status__c = Math.mod(i, 2) == 0 ? 'Novo' : 'Cancelado'
            ));
        }
        insert projetos;
        for (Projeto_Interno__c projeto : projetos) {
            projeto.Prioridade__c = 'Alta';
        }

        Test.startTest();
        update projetos;
        Test.stopTest();

        List<Projeto_Interno__c> salvos = [
            SELECT Status__c, Observacoes__c FROM Projeto_Interno__c WHERE Id IN :projetos
        ];
        System.assertEquals(200, salvos.size(), 'Todos os projetos atualizados devem ser encontrados');
        for (Projeto_Interno__c salvo : salvos) {
            System.assertEquals(
                salvo.Status__c == 'Novo' ? ALERTA : null,
                salvo.Observacoes__c,
                'Alerta incorreto para o projeto ' + salvo.Id + ' com status ' + salvo.Status__c
            );
        }
    }

    @IsTest
    static void preservaObservacoesQueCabemESubstituiQuandoExcede() {
        Integer limite = Projeto_Interno__c.Observacoes__c.getDescribe().getLength();
        Integer tamanhoQueCabe = limite - ALERTA.length() - 1;
        String texto = '';
        for (Integer i = 0; i < tamanhoQueCabe; i++) {
            texto += 'x';
        }
        List<Projeto_Interno__c> projetos = new List<Projeto_Interno__c>{
            new Projeto_Interno__c(Name = 'Cabe', Prioridade__c = 'Baixa', Status__c = 'Novo', Observacoes__c = texto),
            new Projeto_Interno__c(Name = 'Excede', Prioridade__c = 'Baixa', Status__c = 'Novo', Observacoes__c = texto + 'x')
        };
        insert projetos;
        for (Projeto_Interno__c projeto : projetos) {
            projeto.Prioridade__c = 'Alta';
        }

        Test.startTest();
        update projetos;
        Test.stopTest();

        Map<Id, Projeto_Interno__c> salvos = new Map<Id, Projeto_Interno__c>([
            SELECT Observacoes__c FROM Projeto_Interno__c WHERE Id IN :projetos
        ]);
        System.assertEquals(texto + '\n' + ALERTA, salvos.get(projetos[0].Id).Observacoes__c, 'Observações devem ser preservadas quando o alerta cabe');
        System.assertEquals(ALERTA, salvos.get(projetos[1].Id).Observacoes__c, 'Observações devem ser substituídas quando o alerta excede o limite');
    }
}
