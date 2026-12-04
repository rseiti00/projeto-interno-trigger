// Use .apex files to store anonymous Apex.
// You can execute anonymous Apex in VS Code by selecting the
//     apex text and running the command:
//     SFDX: Execute Anonymous Apex with Currently Selected Text
// You can also execute the entire file by running the command:
//     SFDX: Execute Anonymous Apex with Editor Contents

string tempvar = 'Enter_your_name_here';
System.debug('Hello World!');
System.debug('My name is ' + tempvar);

BuscaConta nc = new BuscaConta();
nc.printContas();

BuscaLead nl = new BuscaLead('Working - Contacted');
nl.printLeads();

RetrieveContacts rc = new RetrieveContacts();
rc.printContacts();

BigOpportunities bo = new BigOpportunities();
bo.printOpportunities();