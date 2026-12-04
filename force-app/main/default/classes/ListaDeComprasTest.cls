@IsTest
private class ListaDeComprasTest {
    @IsTest
    static void constructorInitializesList() {
        ListaDeCompras lista = new ListaDeCompras('Mercado');

        System.assertEquals('Mercado', lista.nomeDaLista);
        System.assertNotEquals(null, lista.itens);
        System.assertEquals(0, lista.itens.size());
    }

    @IsTest
    static void addsItemsAndPrintsList() {
        ListaDeCompras lista = new ListaDeCompras('Mercado');

        lista.adicionarItem('Arroz');
        lista.adicionarItem('Feijao');
        lista.imprimirLista();

        System.assertEquals(2, lista.itens.size());
        System.assertEquals('Arroz', lista.itens[0]);
        System.assertEquals('Feijao', lista.itens[1]);
    }
}