public with sharing class Empresa {

    public Map <String, Double> funcionarios {get; set;}

    public Empresa() {
        this.funcionarios = new Map<String, Double>();
    }

    public void adicionarFuncionario(String nome, Double salario) {
        funcionarios.put(nome, salario);
    }

    public void imprimirFuncionarios() {
        for(String nome : funcionarios.keySet()) {
            system.debug(nome + ': ' + funcionarios.get(nome));
        }
    }
}