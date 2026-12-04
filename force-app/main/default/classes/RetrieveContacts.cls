public with sharing class RetrieveContacts {

    public Map<Account, List<Contact>> accountContacts { get; set; }

    public RetrieveContacts() {
        accountContacts = new Map<Account, List<Contact>>();
        List<Account> accounts = [SELECT Id, Name FROM Account];

        for (Account acc : accounts) {
            List<Contact> contacts = [SELECT Id, FirstName, LastName FROM Contact WHERE AccountId = :acc.Id];
            accountContacts.put(acc, contacts);
        }
    }

    public void printContacts() {
        for (Account account : accountContacts.keySet()) {
            for (Contact contact : accountContacts.get(account)) {
                System.debug(
                    'A conta ' + account.Name + ' tem o contato ' +
                    contact.FirstName + ' ' + contact.LastName
                );
            }
        }
    }
    
}