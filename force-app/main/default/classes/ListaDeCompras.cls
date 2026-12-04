public with sharing class ListaDeCompras {
    
    public String nomeDaLista {get; set;}
    public List<String> itens {get; set;} 

    public ListaDeCompras(String nomeDaLista) {
        this.nomeDaLista = nomeDaLista;
        this.itens = new List<String>();
    }


    public void adicionarItem(String item) {
        itens.add(item);
    }
   
    public void imprimirLista() {
        system.debug('Lista: ' + nomeDaLista + ':');
        for(String item : itens) {
            system.debug('- ' + item);
        }
    }
    
}