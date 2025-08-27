import { LightningElement, wire, track, api } from 'lwc';
import getUser from '@salesforce/apex/InhuurPortaalController.getUser';
import handleSendTerugbelVerzoek from '@salesforce/apex/InhuurPortaalController.sendTerugbelVerzoek';
import handleSendAanvraag from '@salesforce/apex/InhuurPortaalController.sendAanvraag';
import deleteFile from '@salesforce/apex/InhuurPortaalController.deleteFile';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import Id from '@salesforce/user/Id';

export default class InhuurPortaalInzetAanvragen extends NavigationMixin(LightningElement) {
    title = 'Functieprofiel';

    directieAkkoord = false;

    functieProfiel;
    belMomentZSM;
    belMoment;

    voorkeursKandidaatCheckbox;
    voorkeursKandidaatName;
    voorkeursKandidaatEmail;
    voorkeursKandidaatTarief;
    voorkeursKandidaatTel;

    functieTitel;
    functieEisen;
    kostenPlaats; 
    werkzaamheden;
    standplaats;
    uurTarief;
    aantalUren;
    startDatum;
    duurOpdracht;
    mogelijkheidOvernemen;
    mogelijkheidVerlengen = false;
    duurVerlenging;
    deadlineCV;
    aanvulling;

    contactpersoon;
    emailContactPersoon;
    telContactPersoon;
    goedkeurderNaam1;
    goedkeurderEmail1;
    goedkeurderNaam2;
    goedkeurderEmail2;
    tekeningsBevoegdeNaam;
    tekeningsBevoegdeEmail;

    user;
    
    showDeadlineInleverenCVs;
    showMogelijkheidOvernemen;
    showGoedkeurderVelden;
    showVoorkeurskandidaatScherm;

    @track documentAttachmentIds = [];
    @track documentsAttachment = [];

    showDirectieAkkoordScherm = false;
    startScherm = true;
    vacatureScherm = false;
    opdrachtgeverScherm = false;
    thankYouPage = false;
    voorkeursKandidaatCheckbox = false;

    loading = false;
    accountName;

    get goedkeurders1(){
        switch(this.accountName) {
            case 'Noordwest Ziekenhuisgroep':
               return null;
            break;
            case 'Windesheim':
                return [
                    { label: 'Irene Tiepel', value: 'Irene Tiepel'},
                    { label: 'Ramon van Enk', value: 'Ramon van Enk' },
                    { label: 'Richard Netelbeek', value: 'Richard Netelbeek'},
                    { label: 'Rikus Marring', value: 'Rikus Marring'},
                    { label: 'Silvia Verkleij', value: 'Silvia Verkleij'},
                    { label: 'Robert Kremer', value: 'Robert Kremer'}
                ];
            break;
            case 'Brinks':
                return [
                    { label: 'E.J.W. Prins', value: 'E.J.W. Prins' },
                    { label: 'P. de Jong', value: 'P. de Jong' },
                    { label: 'W.J.S. Dieleman', value: 'W.J.S. Dieleman' },
                    { label: 'G. Elings', value: 'G. Elings' },
                    { label: 'R.A. Lokollo', value: 'R.A. Lokollo' },
                    { label: 'M. van Renssen', value: 'M. van Renssen' },
                    { label: 'M. Takken', value: 'M. Takken' },
                    { label: 'L. Been', value: 'L. Been' },
                    { label: 'N.G. Krens', value: 'N.G. Krens' },
                    { label: 'O.C. van den Bout', value: 'O.C. van den Bout' },
                    { label: 'N.E.G. Mastrorocco - Meijerink', value: 'N.E.G. Mastrorocco - Meijerink' },
                    { label: 'F. Bouman', value: 'F. Bouman' },
                    { label: 'S.G. Verboom', value: 'S.G. Verboom' },
                    { label: 'M.S. Wiersma', value: 'M.S. Wiersma' },
                    { label: 'R.E. Franssen', value: 'R.E. Franssen' },
                    { label: 'C.A.F. Besuijen', value: 'C.A.F. Besuijen' },
                    { label: 'L. Antoni', value: 'L. Antoni' },
                    { label: 'M. Leeflang', value: 'M. Leeflang' },
                    { label: 'A.R. Schaafsma', value: 'A.R. Schaafsma' },
                    { label: 'R.L. van Eijndt', value: 'R.L. van Eijndt' },
                    { label: 'N. Puskas', value: 'N. Puskas' },
                    { label: 'M. Meijer', value: 'M. Meijer' },
                    { label: 'B.J.W. Degenhart', value: 'B.J.W. Degenhart' },
                    { label: 'K. Degenkamp', value: 'K. Degenkamp' },
                    { label: 'J. Pafort', value: 'J. Pafort' },
                    { label: 'M.H.C. van Ruitenbeek', value: 'M.H.C. van Ruitenbeek' },
                    { label: 'D.P. Kuipers', value: 'D.P. Kuipers' },
                    { label: 'R.P. van der Schaft', value: 'R.P. van der Schaft' },
                    { label: 'N.H.J. van Duinen', value: 'N.H.J. van Duinen' },
                    { label: 'M. Nooteboom', value: 'M. Nooteboom' },
                    { label: 'B.J. van der Wal', value: 'B.J. van der Wal' },
                    { label: 'M.L. van \'t Erve', value: 'M.L. van \'t Erve' },
                    { label: 'S. van der Kam', value: 'S. van der Kam' },
                    { label: 'E.C. Kerkhoff', value: 'E.C. Kerkhoff' },
                    { label: 'S. van der Kam', value: 'S. van der Kam' },
                    { label: 'J.E. Theunissen', value: 'J.E. Theunissen' },
                    { label: 'Y. Klaassens', value: 'Y. Klaassens' },
                    { label: 'W. Hernalsteen', value: 'W. Hernalsteen' },
                    { label: 'B.A. Rodenberg', value: 'B.A. Rodenberg' },
                    { label: 'K.E.P. Benoit', value: 'K.E.P. Benoit' },
                    { label: 'A. Rosendaal', value: 'A. Rosendaal' },
                    { label: 'D.A. Lubberts', value: 'D.A. Lubberts' },
                    { label: 'E. Haverkamp', value: 'E. Haverkamp' },
                    { label: 'P Joris', value: 'P Joris' },
                    { label: 'M. Janssen', value: 'M. Janssen' },
                    { label: 'D.J. de Jong', value: 'D.J. de Jong' },
                    { label: 'A.M. Willmes', value: 'A.M. Willmes' },
                    { label: 'A.C. Bruijnis', value: 'A.C. Bruijnis' },
                    { label: 'J. Asscheman', value: 'J. Asscheman' },
                    
                ];
            break;
            default:
                return [
                    { label: 'Test Goedkeurder', value: 'Test Goedkeurder'}
                ];
        }

    }
    get goedkeurders2(){
        switch(this.accountName) {
            case 'Noordwest Ziekenhuisgroep':
               return null;
            break;
            case 'Windesheim':
                return [
                    { label: 'Irene Tiepel', value: 'Irene Tiepel'},
                    { label: 'Ramon van Enk', value: 'Ramon van Enk' },
                    { label: 'Richard Netelbeek', value: 'Richard Netelbeek'},
                    { label: 'Rikus Marring', value: 'Rikus Marring'},
                    { label: 'Silvia Verkleij', value: 'Silvia Verkleij'},
                    { label: 'Robert Kremer', value: 'Robert Kremer'}
                ];
            break;
            case 'Brinks':
                return [
                    { label: 'E.J.W. Prins', value: 'E.J.W. Prins' },
                    { label: 'P. de Jong', value: 'P. de Jong' },
                    { label: 'W.J.S. Dieleman', value: 'W.J.S. Dieleman' },
                    { label: 'G. Elings', value: 'G. Elings' },
                    { label: 'R.A. Lokollo', value: 'R.A. Lokollo' },
                    { label: 'M. van Renssen', value: 'M. van Renssen' },
                    { label: 'M. Takken', value: 'M. Takken' },
                    { label: 'L. Been', value: 'L. Been' },
                    { label: 'N.G. Krens', value: 'N.G. Krens' },
                    { label: 'O.C. van den Bout', value: 'O.C. van den Bout' },
                    { label: 'N.E.G. Mastrorocco - Meijerink', value: 'N.E.G. Mastrorocco - Meijerink' },
                    { label: 'F. Bouman', value: 'F. Bouman' },
                    { label: 'S.G. Verboom', value: 'S.G. Verboom' },
                    { label: 'M.S. Wiersma', value: 'M.S. Wiersma' },
                    { label: 'R.E. Franssen', value: 'R.E. Franssen' },
                    { label: 'C.A.F. Besuijen', value: 'C.A.F. Besuijen' },
                    { label: 'L. Antoni', value: 'L. Antoni' },
                    { label: 'M. Leeflang', value: 'M. Leeflang' },
                    { label: 'A.R. Schaafsma', value: 'A.R. Schaafsma' },
                    { label: 'R.L. van Eijndt', value: 'R.L. van Eijndt' },
                    { label: 'N. Puskas', value: 'N. Puskas' },
                    { label: 'M. Meijer', value: 'M. Meijer' },
                    { label: 'B.J.W. Degenhart', value: 'B.J.W. Degenhart' },
                    { label: 'K. Degenkamp', value: 'K. Degenkamp' },
                    { label: 'J. Pafort', value: 'J. Pafort' },
                    { label: 'M.H.C. van Ruitenbeek', value: 'M.H.C. van Ruitenbeek' },
                    { label: 'D.P. Kuipers', value: 'D.P. Kuipers' },
                    { label: 'R.P. van der Schaft', value: 'R.P. van der Schaft' },
                    { label: 'N.H.J. van Duinen', value: 'N.H.J. van Duinen' },
                    { label: 'M. Nooteboom', value: 'M. Nooteboom' },
                    { label: 'B.J. van der Wal', value: 'B.J. van der Wal' },
                    { label: 'M.L. van \'t Erve', value: 'M.L. van \'t Erve' },
                    { label: 'S. van der Kam', value: 'S. van der Kam' },
                    { label: 'E.C. Kerkhoff', value: 'E.C. Kerkhoff' },
                    { label: 'S. van der Kam', value: 'S. van der Kam' },
                    { label: 'J.E. Theunissen', value: 'J.E. Theunissen' },
                    { label: 'Y. Klaassens', value: 'Y. Klaassens' },
                    { label: 'W. Hernalsteen', value: 'W. Hernalsteen' },
                    { label: 'B.A. Rodenberg', value: 'B.A. Rodenberg' },
                    { label: 'K.E.P. Benoit', value: 'K.E.P. Benoit' },
                    { label: 'A. Rosendaal', value: 'A. Rosendaal' },
                    { label: 'D.A. Lubberts', value: 'D.A. Lubberts' },
                    { label: 'E. Haverkamp', value: 'E. Haverkamp' },
                    { label: 'P Joris', value: 'P Joris' },
                    { label: 'M. Janssen', value: 'M. Janssen' },
                    { label: 'D.J. de Jong', value: 'D.J. de Jong' },
                    { label: 'A.M. Willmes', value: 'A.M. Willmes' },
                    { label: 'A.C. Bruijnis', value: 'A.C. Bruijnis' },
                    { label: 'J. Asscheman', value: 'J. Asscheman' },
                    
                ];
            break;
            default:
                return [
                    { label: 'Test Goedkeurder', value: 'Test Goedkeurder'}
                ];
        }
    }
    get goedkeurders3(){
        switch(this.accountName) {
            case 'Noordwest Ziekenhuisgroep':
               return null;
            break;
            case 'Windesheim':
                return [
                    { label: 'Irene Tiepel', value: 'Irene Tiepel'},
                    { label: 'Ramon van Enk', value: 'Ramon van Enk' },
                    { label: 'Richard Netelbeek', value: 'Richard Netelbeek'},
                    { label: 'Rikus Marring', value: 'Rikus Marring'},
                    { label: 'Silvia Verkleij', value: 'Silvia Verkleij'},
                    { label: 'Robert Kremer', value: 'Robert Kremer'}
                ];
            break;
            case 'Brinks':
                return [
                    { label: 'E.J.W. Prins', value: 'E.J.W. Prins' },
                    { label: 'P. de Jong', value: 'P. de Jong' },
                    { label: 'W.J.S. Dieleman', value: 'W.J.S. Dieleman' },
                    { label: 'G. Elings', value: 'G. Elings' },
                    { label: 'R.A. Lokollo', value: 'R.A. Lokollo' },
                    { label: 'M. van Renssen', value: 'M. van Renssen' },
                    { label: 'M. Takken', value: 'M. Takken' },
                    { label: 'L. Been', value: 'L. Been' },
                    { label: 'N.G. Krens', value: 'N.G. Krens' },
                    { label: 'O.C. van den Bout', value: 'O.C. van den Bout' },
                    { label: 'N.E.G. Mastrorocco - Meijerink', value: 'N.E.G. Mastrorocco - Meijerink' },
                    { label: 'F. Bouman', value: 'F. Bouman' },
                    { label: 'S.G. Verboom', value: 'S.G. Verboom' },
                    { label: 'M.S. Wiersma', value: 'M.S. Wiersma' },
                    { label: 'R.E. Franssen', value: 'R.E. Franssen' },
                    { label: 'C.A.F. Besuijen', value: 'C.A.F. Besuijen' },
                    { label: 'L. Antoni', value: 'L. Antoni' },
                    { label: 'M. Leeflang', value: 'M. Leeflang' },
                    { label: 'A.R. Schaafsma', value: 'A.R. Schaafsma' },
                    { label: 'R.L. van Eijndt', value: 'R.L. van Eijndt' },
                    { label: 'N. Puskas', value: 'N. Puskas' },
                    { label: 'M. Meijer', value: 'M. Meijer' },
                    { label: 'B.J.W. Degenhart', value: 'B.J.W. Degenhart' },
                    { label: 'K. Degenkamp', value: 'K. Degenkamp' },
                    { label: 'J. Pafort', value: 'J. Pafort' },
                    { label: 'M.H.C. van Ruitenbeek', value: 'M.H.C. van Ruitenbeek' },
                    { label: 'D.P. Kuipers', value: 'D.P. Kuipers' },
                    { label: 'R.P. van der Schaft', value: 'R.P. van der Schaft' },
                    { label: 'N.H.J. van Duinen', value: 'N.H.J. van Duinen' },
                    { label: 'M. Nooteboom', value: 'M. Nooteboom' },
                    { label: 'B.J. van der Wal', value: 'B.J. van der Wal' },
                    { label: 'M.L. van \'t Erve', value: 'M.L. van \'t Erve' },
                    { label: 'S. van der Kam', value: 'S. van der Kam' },
                    { label: 'E.C. Kerkhoff', value: 'E.C. Kerkhoff' },
                    { label: 'S. van der Kam', value: 'S. van der Kam' },
                    { label: 'J.E. Theunissen', value: 'J.E. Theunissen' },
                    { label: 'Y. Klaassens', value: 'Y. Klaassens' },
                    { label: 'W. Hernalsteen', value: 'W. Hernalsteen' },
                    { label: 'B.A. Rodenberg', value: 'B.A. Rodenberg' },
                    { label: 'K.E.P. Benoit', value: 'K.E.P. Benoit' },
                    { label: 'A. Rosendaal', value: 'A. Rosendaal' },
                    { label: 'D.A. Lubberts', value: 'D.A. Lubberts' },
                    { label: 'E. Haverkamp', value: 'E. Haverkamp' },
                    { label: 'P Joris', value: 'P Joris' },
                    { label: 'M. Janssen', value: 'M. Janssen' },
                    { label: 'D.J. de Jong', value: 'D.J. de Jong' },
                    { label: 'A.M. Willmes', value: 'A.M. Willmes' },
                    { label: 'A.C. Bruijnis', value: 'A.C. Bruijnis' },
                    { label: 'J. Asscheman', value: 'J. Asscheman' },
                    
                ];
            break;
            default:
                return [
                    { label: 'Test Goedkeurder', value: 'Test Goedkeurder'}
                ];
        }
    }

    get functieProfielOptions() {
        return [
            { label: 'Ja', value: 'Ja' },
            { label: 'Nog niet helemaal', value: 'Nog niet helemaal' }
        ];
    }

    get mogelijkheidVerlengenOptions() {
        return [
            { label: 'Ja', value: 'Ja' },
            { label: 'Nee', value: 'Nee' }
        ];
    }

    get voorkeursKandidaatCheckboxOptions() {
        return [
            { label: 'Ja', value: 'Ja' },
            { label: 'Nee', value: 'Nee' }
        ];
    }

    get mogelijkheidOvernemenOptions() {
        return [
            { label: 'Ja', value: 'Ja' },
            { label: 'Nee', value: 'Nee' }
        ];
    }

    get directieAkkoordOptions() {
        return [
            { label: 'Ja', value: 'Ja' },
            { label: 'Nee', value: 'Nee' }
        ];
    }

    get belMomentZSMOptions() {
        return [
            { label: 'Graag zo spoedig mogelijk', value: 'Graag zo spoedig mogelijk' },
            { label: 'Graag op een ander moment', value: 'Graag op een ander moment' }
        ];
    }

    get aantalUrenOptions() {
        return [
            { label: '8', value: '8' },
            { label: '16', value: '16' },
            { label: '24', value: '24' },
            { label: '28', value: '28' },
            { label: '32', value: '32' },
            { label: '36', value: '36' },
            { label: '38', value: '38' },
            { label: '40', value: '40' },
            { label: '24-40', value: '24 - 40' },
            { label: '28-40', value: '28 - 40' },
            { label: '32-40', value: '32 - 40' },
            { label: '36-40', value: '36 - 40' }
        ];
    }


    get directieAkkoordBool(){
        if(this.directieAkkoord == 'Ja'){
            return true;
        }else{
            return false;
        }
    }
    get belMomentIsZSM(){
        if(this.belMomentZSM == null || this.belMomentZSM =='Graag zo spoedig mogelijk'){
            return true;
        }else{
            return false;
        }
    }
    get functieProfielNietScherp() {
        if(this.functieProfiel == null || this.functieProfiel == 'Ja'){
            return false;
        }else{
            return true;
        }
    }

    get belMomentNietZSM() {
        if(this.functieProfiel == null || this.functieProfiel == 'Graag zo spoeding mogelijk'){
            return false;
        }else{
            return true;
        }
    }

    get mogelijkheidVerlengenBoolean(){
        if(this.mogelijkheidVerlengen == 'Ja'){
            return true;
        }else{
            return false;
        }
    }

    get voorkeursKandidaatJa(){
        if(this.voorkeursKandidaatCheckbox == 'Ja'){
            return true;
        }else{
            return false;
        }
    }

    @wire(getUser, {userId: Id })
    wiredUser(result) {
        if (result.data) {
               this.user = result.data;
               if(this.user.FirstName != null){
                    this.contactpersoon =  this.user.FirstName + ' ' +this.user.LastName;
               }else{
                    this.contactpersoon =   +this.user.LastName;
               }
               this.emailContactPersoon = this.user.Email;
               this.telContactPersoon = this.user.Phone;
               this.setCompanySpecificValues(this.user.AccountName__c);
               this.accountName = this.user.AccountName__c;
               console.log(this.accountName);
        } else if (result.error) {
            console.log('Error: ' + result.error.body.message);
        }
    }

    setCompanySpecificValues(accountName){
        switch(accountName) {
            case 'Noordwest Ziekenhuisgroep':
               this.showDeadlineInleverenCVs = true;
               this.showMogelijkheidOvernemen = true;
               this.showGoedkeurderVelden = false;
               this.showKostenplaatsVelden = false;
               this.showVoorkeurskandidaatScherm = false;
               this.showDirectieAkkoordScherm = false;
            break;
            case 'Windesheim':
                this.showDeadlineInleverenCVs = false;
                this.showMogelijkheidOvernemen = false;
                this.showGoedkeurderVelden = true;
                this.showKostenplaatsVelden = true;
                this.showVoorkeurskandidaatScherm = false;
                this.showDirectieAkkoordScherm = false;
            break;
            case 'Brinks':
                this.showDeadlineInleverenCVs = false;
                this.showMogelijkheidOvernemen = false;
                this.showGoedkeurderVelden = true;
                this.showKostenplaatsVelden = false;
                this.showVoorkeurskandidaatScherm = true;
                this.showDirectieAkkoordScherm = true;
                this.startScherm = false;
                this.title = 'Aanvraag akkoord'
            break;
            default:
                this.showDeadlineInleverenCVs = true;
                this.showMogelijkheidOvernemen = true;
                this.showGoedkeurderVelden = true;
                this.showKostenplaatsVelden = true;
                this.showVoorkeurskandidaatScherm = true;
                this.showDirectieAkkoordScherm = true;
        }
    }

    isInputValid(className) {
        let isValid = true;
        let inputFields = this.template.querySelectorAll(className);
        inputFields.forEach(inputField => {
            if(!inputField.checkValidity()) {
                inputField.reportValidity();
                isValid = false;
            }
        });
        return isValid;
    }

    
    handleVolgendeValidatie(event){
        this.loading = true;
        var goedkeurdersGegevens = '{ "goedkeurderNaam1":"'+  this.goedkeurderNaam1
         + '", "goedkeurderEmail1":"'+  this.goedkeurderEmail1 
         + '", "goedkeurderNaam2":"'+  this.goedkeurderNaam2 
         + '", "goedkeurderEmail2":"'+  this.goedkeurderEmail2 
         + '", "tekeningsBevoegdeEmail":"'+  this.tekeningsBevoegdeEmail 
         + '", "tekeningsBevoegdeNaam":"'+  this.tekeningsBevoegdeNaam 
         + '"}';

        var voorkeursKandidaatgegevens = '{ "voorkeursKandidaatName":"'+  this.voorkeursKandidaatName
        + '", "voorkeursKandidaatEmail":"'+  this.voorkeursKandidaatEmail 
        + '", "voorkeursKandidaatTarief":"'+  this.voorkeursKandidaatTarief 
        + '", "voorkeursKandidaatTel":"'+  this.voorkeursKandidaatTel
        + '"}';

        var voorkeursKandidaatBoolean;
        if(this.voorkeursKandidaatCheckbox == 'Ja'){
            voorkeursKandidaatBoolean = true;
        }else{
            voorkeursKandidaatBoolean = false;
        }

        handleSendAanvraag({functieTitel: this.functieTitel, functieEisen: this.functieEisen, werkzaamheden: this.werkzaamheden, standplaats: this.standplaats,
            uurTarief: this.uurTarief, aantalUren: this.aantalUren, startDatum: this.startDatum, duurOpdracht: this.duurOpdracht,
            mogelijkheidVerlengen: this.mogelijkheidVerlengen, mogelijkheidOvernemen: this.mogelijkheidOvernemen, duurVerlenging: this.duurVerlenging, deadlineCV: this.deadlineCV, aanvulling: this.aanvulling,
            contactpersoon: this.contactpersoon, emailContactPersoon: this.emailContactPersoon, telContactPersoon: this.telContactPersoon,
            documentIds: this.documentAttachmentIds, goedkeurderVelden: goedkeurdersGegevens, voorkeursKandidaatgegevens: voorkeursKandidaatgegevens,voorkeursKandidaatCheckbox: voorkeursKandidaatBoolean,
            showDeadlineInleverenCVs: this.showDeadlineInleverenCVs, showMogelijkheidOvernemen: this.showMogelijkheidOvernemen, showGoedkeurderVelden: this.showGoedkeurderVelden, 
            kostenPlaats: this.kostenPlaats, u: this.user})
       .then(result => {
            console.log(result);
            this.resetValues();
            this.validatieScherm = false;
            this.thankYouPage = true;
            this.title = 'Dankjewel!';
            this.loading = false;
       })
    }

    handleUploadAttachmentFinished(event) {
        const uploadedFiles = event.detail.files;
        uploadedFiles.forEach(element => {
            this.documentsAttachment.push(element);
            this.documentAttachmentIds.push(element.documentId)  
        });
    }

    handleDeleteFileAttachment(event){
        var fileId = event.currentTarget.id.substring(0,18);
        console.log(fileId);
        var indexToDelete = 0;
        this.documentsAttachment.forEach((element, index) => {
            if(element.documentId == fileId){
                indexToDelete = index;
            }
        })
        this.documentsAttachment.splice(indexToDelete, 1);
        this.documentAttachmentIds.splice(indexToDelete, 1);

        deleteFile({documentId: fileId})
        .then(result =>{
           
        })
    }

 handleVolgendeStartScherm(event){
        if(this.isInputValid('.validateStartScherm')){
            if(this.functieProfielNietScherp){
                handleSendTerugbelVerzoek({belMomentZSM: this.belMomentZSM, belMoment: this.belMoment, u: this.user})   
                .then(result => {
                    console.log(result);
                    const evt = new ShowToastEvent({
                        title: 'Terugbelverzoek verstuurd!',
                        message: 'Er is een confirmatie verzonden naar uw email',
                        variant: 'success'
                    });
                    this.dispatchEvent(evt);
                    this.resetValues();
                })
            }else{
                if(this.showVoorkeurskandidaatScherm){
                    this.startScherm = false;
                    this.voorkeurskandidaatScherm = true;
                    this.title = 'Voorkeurskandidaat';
                }else{
                    this.startScherm = false;
                    this.vacatureScherm = true;
                    this.title = 'Gegevens aanvraag';
                }
            }
        }
    }

    handleVolgendeDirectieAkkoord(event){
        if(this.isInputValid('.validateDirectieAkkoord')){
            this.showDirectieAkkoordScherm = false;
            this.startScherm = true;
            this.title = 'Functieprofiel';
        }
    }

    
    handleVorigeVoorkeurskandidaat(event){
        this.voorkeurskandidaatScherm = false;
        this.startScherm = true;
        this.title = 'Functieprofiel';
    }

    handleVolgendeVoorkeurskandidaat(event){
        if(this.isInputValid('.validateVoorkeurskandidaat')){
            this.voorkeurskandidaatScherm = false;
            this.vacatureScherm = true;
            this.title = 'Gegevens aanvraag';
        }
    }

    handleVorigeVacature(event){
        if(this.showVoorkeurskandidaatScherm){
            this.vacatureScherm = false;
            this.voorkeurskandidaatScherm = true;
            this.title = 'Voorkeurskandidaat';
        }else{
            this.vacatureScherm = false;
            this.startScherm = true;
            this.title = 'Functieprofiel';
        }
    }

    handleVolgendeVacature(event){
        if(this.isInputValid('.validateVacature')){
            this.vacatureScherm = false;
            this.opdrachtgeverScherm = true;
            this.title = 'Contactpersoon opdrachtgever';
        }
    }

    handleVorigeOpdrachtgever(event){
        this.opdrachtgeverScherm = false;
        this.vacatureScherm = true;
        this.title = 'Gegevens aanvraag';
    }

    handleVolgendeOpdrachtgever(event){
        if(this.isInputValid('.validateOpdrachtgever')){
            this.opdrachtgeverScherm = false;
            this.validatieScherm = true;
            this.title = 'Controleer de ingevoerde gegevens';
        }
    }

    handleVorigeValidatie(event){
        this.opdrachtgeverScherm = true;
        this.validatieScherm = false;
        this.title = 'Contactpersoon opdrachtgever';
    }


    handleBackToHome(event){
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/'
            }
        })
    }

    handleBackToAanvraag(event){
        this.thankYouPage = false;
        this.startScherm = true;
        this.title = 'Functieprofiel';
    }

    handleDirectieAkkoordChange(event){
        this.directieAkkoord = event.detail.value;
    }

    handleFunctieProfielChange(event){
        this.functieProfiel = event.detail.value;
    }
    handleBelMomentZSMChange(event){
        this.belMomentZSM = event.detail.value;
    }
    handleBelMomentChange(event){
        this.belMoment = event.detail.value;
    }

    handleVoorkeursKandidaatCheckboxChange(event){
        this.voorkeursKandidaatCheckbox = event.detail.value;
        if(this.voorkeursKandidaatCheckbox == 'Ja'){
            this.voorkeursKandidaatCheckboxShow = true;
        }else{
            this.voorkeursKandidaatCheckboxShow = false;
        }
    }
    handlevoorkeursKandidaatNameChange(event){
        this.voorkeursKandidaatName = event.detail.value;
    }
    handleEmailVoorkeursKandidaatChange(event){
        this.voorkeursKandidaatEmail = event.detail.value;
    }
    handleVoorkeursKandidaatTelChange(event){
        this.voorkeursKandidaatTel = event.detail.value;
    }
    handlevoorkeursKandidaatUurTariefChange(event){
        this.voorkeursKandidaatTarief = event.detail.value;
        this.uurTarief = event.detail.value;
    }

    handleFunctieTitelChange(event){
        this.functieTitel = event.detail.value;
    }
    handleFunctieEisenChange(event){
        this.functieEisen = event.detail.value;
    }
    handleKostenPlaatsChange(event){
        this.kostenPlaats = event.detail.value;
    }
    handleWerkzaamhedenChange(event){
        this.werkzaamheden = event.detail.value;
    }
    handleStandplaatsChange(event){
        this.standplaats = event.detail.value;
    }
    handleUurTariefChange(event){
        this.uurTarief = event.detail.value;
    }
    handleAantalUrenChange(event){
        this.aantalUren = event.detail.value;
    }
    handleStartDatumChange(event){
        this.startDatum = event.detail.value;
    }
    handleDuurOpdrachtChange(event){
        this.duurOpdracht = event.detail.value;
    }

    handleMogelijkheidOvernemenChange(event){
        this.mogelijkheidOvernemen = event.detail.value;
    }

    handleMogelijkheidVerlengenChange(event){
        this.mogelijkheidVerlengen = event.detail.value;
    }
    handleDuurVerlengingChange(event){
        this.duurVerlenging = event.detail.value;
    }
    handleDeadlineChange(event){
        this.deadlineCV = event.detail.value;
    }
    handleAanvullingChange(event){
        this.aanvulling = event.detail.value;
    }

    handleContactpersoonChange(event){
        this.contactpersoon = event.detail.value;
    }
    handleEmailContactPersoonChange(event){
        this.emailContactPersoon = event.detail.value;
    }
    handleTelContactPersoonChange(event){
        this.telContactPersoon = event.detail.value;
    }

    handleGoedkeurderNaam1Change(event){
        this.goedkeurderNaam1 = event.detail.value;

        if(this.goedkeurderNaam1 == 'Ramon van Enk'){
            this.goedkeurderEmail1 = 'ramon.van.enk@windesheim.nl';
        }else if(this.goedkeurderNaam1 == 'Richard Netelbeek'){
            this.goedkeurderEmail1 = 'r.netelbeek@windesheim.nl';
        }else if(this.goedkeurderNaam1 == 'Irene Tiepel'){
            this.goedkeurderEmail1 = 'i.m.f.tiepel@windesheim.nl';
        }else if(this.goedkeurderNaam1 == 'Rikus Marring'){
            this.goedkeurderEmail1 = 'r.marring@windesheim.nl';
        }else if(this.goedkeurderNaam1 == 'Silvia Verkleij'){
            this.goedkeurderEmail1 = 'j.s.a.verkleij@windesheim.nl';
        }else if(this.goedkeurderNaam1 == 'Robert Kremer'){
            this.goedkeurderEmail1 = 'r.kremer@windesheim.nl';
        }else if(this.goedkeurderNaam1 == 'E.J.W. Prins'){
            this.goedkeurderEmail1 = 'esdert.prins@brinks.com';
        }else if(this.goedkeurderNaam1 == 'P. de Jong'){
            this.goedkeurderEmail1 = 'pascal.dejong@brinks.com';
        }else if(this.goedkeurderNaam1 == 'W.J.S. Dieleman'){
            this.goedkeurderEmail1 = 'sander.dieleman@brinks.com';
        }else if(this.goedkeurderNaam1 == 'G. Elings'){
            this.goedkeurderEmail1 = 'garmt.elings@brinks.com';
        }else if(this.goedkeurderNaam1 == 'R.A. Lokollo'){
            this.goedkeurderEmail1 = 'raymon.lokollo@brinks.com';
        }else if(this.goedkeurderNaam1 == 'M. van Renssen'){
            this.goedkeurderEmail1 = 'michael.vanrenssen@brinks.com';
        }else if(this.goedkeurderNaam1 == 'M. Takken'){
            this.goedkeurderEmail1 = 'michael.takken@brinks.com';
        }else if(this.goedkeurderNaam1 == 'L. Been'){
            this.goedkeurderEmail1 = 'lisette.been@brinks.com';
        }else if(this.goedkeurderNaam1 == 'N.G. Krens'){
            this.goedkeurderEmail1 = 'nadine.krens@brinks.com';
        }else if(this.goedkeurderNaam1 == 'O.C. van den Bout'){
            this.goedkeurderEmail1 = 'elroy.vandenbout@brinks.com';
        }else if(this.goedkeurderNaam1 == 'N.E.G. Mastrorocco - Meijerink'){
            this.goedkeurderEmail1 = 'nina.meijerink@brinks.com';
        }else if(this.goedkeurderNaam1 == 'F. Bouman'){
            this.goedkeurderEmail1 = 'frank.bouman@brinks.com';
        }else if(this.goedkeurderNaam1 == 'S.G. Verboom'){
            this.goedkeurderEmail1 = 'stephan.verboom@brinks.com';
        }else if(this.goedkeurderNaam1 == 'M.S. Wiersma'){
            this.goedkeurderEmail1 = 'martijn.wiersma@brinks.com';
        }else if(this.goedkeurderNaam1 == 'R.E. Franssen'){
            this.goedkeurderEmail1 = 'rick.franssen@brinks.com';
        }else if(this.goedkeurderNaam1 == 'C.A.F. Besuijen'){
            this.goedkeurderEmail1 = 'charlotte.besuijen@brinks.com';
        }else if(this.goedkeurderNaam1 == 'L. Antoni'){
            this.goedkeurderEmail1 = 'rens.antoni@brinks.com';
        }else if(this.goedkeurderNaam1 == 'M. Leeflang'){
            this.goedkeurderEmail1 = 'marcel.leeflang@brinks.com';
        }else if(this.goedkeurderNaam1 == 'A.R. Schaafsma'){
            this.goedkeurderEmail1 = 'annerichard.schaafsma@brinks.com';
        }else if(this.goedkeurderNaam1 == 'R.L. van Eijndt'){
            this.goedkeurderEmail1 = 'richard.vaneijndt@brinks.com';
        }else if(this.goedkeurderNaam1 == 'N. Puskas'){
            this.goedkeurderEmail1 = 'natacha.puskas@brinks.com';
        }else if(this.goedkeurderNaam1 == 'M. Meijer'){
            this.goedkeurderEmail1 = 'menno.meijer@brinks.com';
        }else if(this.goedkeurderNaam1 == 'B.J.W. Degenhart'){
            this.goedkeurderEmail1 = 'bart.degenhart@brinks.com';
        }else if(this.goedkeurderNaam1 == 'K. Degenkamp'){
            this.goedkeurderEmail1 = 'kevin.degenkamp@brinks.com';
        }else if(this.goedkeurderNaam1 == 'J. Pafort'){
            this.goedkeurderEmail1 = 'joyce.pafort@brinks.com';
        }else if(this.goedkeurderNaam1 == 'M.H.C. van Ruitenbeek'){
            this.goedkeurderEmail1 = 'marco.vanruitenbeek@brinks.com';
        }else if(this.goedkeurderNaam1 == 'D.P. Kuipers'){
            this.goedkeurderEmail1 = 'dennis.kuipers@brinks.com';
        }else if(this.goedkeurderNaam1 == 'R.P. van der Schaft'){
            this.goedkeurderEmail1 = 'peter.vanderschaft@brinks.com';
        }else if(this.goedkeurderNaam1 == 'N.H.J. van Duinen'){
            this.goedkeurderEmail1 = 'nanko.vanduinen@brinks.com';
        }else if(this.goedkeurderNaam1 == 'M. Nooteboom'){
            this.goedkeurderEmail1 = 'marcel.nooteboom@brinks.com';
        }else if(this.goedkeurderNaam1 == 'B.J. van der Wal'){
            this.goedkeurderEmail1 = 'berend.vanderwal@brinks.com';
        }else if(this.goedkeurderNaam1 == 'M.L. van \'t Erve'){
            this.goedkeurderEmail1 = 'marlous.vanterve@brinks.com';
        }else if(this.goedkeurderNaam1 == 'S. van der Kam'){
            this.goedkeurderEmail1 = 'sybrigje.vanderkam@brinks.com';
        }else if(this.goedkeurderNaam1 == 'E.C. Kerkhoff'){
            this.goedkeurderEmail1 = 'Erik.Kerkhoff@brinks.com';
        }else if(this.goedkeurderNaam1 == 'S. van der Kam'){
            this.goedkeurderEmail1 = 'sybrigje.vanderkam@brinks.com';
        }else if(this.goedkeurderNaam1 == 'J.E. Theunissen'){
            this.goedkeurderEmail1 = 'judith.theunissen@brinks.com';
        }else if(this.goedkeurderNaam1 == 'Y. Klaassens'){
            this.goedkeurderEmail1 = 'yvonne.klaassens@brinks.com';
        }else if(this.goedkeurderNaam1 == 'W. Hernalsteen'){
            this.goedkeurderEmail1 = 'wim.hernalsteen@brinks.com';
        }else if(this.goedkeurderNaam1 == 'B.A. Rodenberg'){
            this.goedkeurderEmail1 = 'bas.rodenberg@brinks.com';
        }else if(this.goedkeurderNaam1 == 'K.E.P. Benoit'){
            this.goedkeurderEmail1 = 'kris.benoit@brinks.com';
        }else if(this.goedkeurderNaam1 == 'A. Rosendaal'){
            this.goedkeurderEmail1 = 'annemaree.rosendaal@brinks.com';
        }else if(this.goedkeurderNaam1 == 'D.A. Lubberts'){
            this.goedkeurderEmail1 = 'alex.lubberts@brinks.com';
        }else if(this.goedkeurderNaam1 == 'E. Haverkamp'){
            this.goedkeurderEmail1 = 'evelien.haverkamp@brinks.com';
        }else if(this.goedkeurderNaam1 == 'P Joris'){
            this.goedkeurderEmail1 = 'peter.joris@brinks.com';
        }else if(this.goedkeurderNaam1 == 'M. Janssen'){
            this.goedkeurderEmail1 = 'miranda.janssen@brinks.com';
        }else if(this.goedkeurderNaam1 == 'D.J. de Jong'){
            this.goedkeurderEmail1 = 'dimitri.dejong@brinks.com';
        }else if(this.goedkeurderNaam1 == 'A.M. Willmes'){
            this.goedkeurderEmail1 = 'ad.willmes@brinks.com';
        }else if(this.goedkeurderNaam1 == 'A.C. Bruijnis'){
            this.goedkeurderEmail1 = 'bram.bruijnis@brinks.com';
        }else if(this.goedkeurderNaam1 == 'J. Asscheman'){
            this.goedkeurderEmail1 = 'hans.asscheman@brinks.com';
        }
    }

    handleGoedkeurderNaam2Change(event){
        this.goedkeurderNaam2 = event.detail.value;

        if(this.goedkeurderNaam2 == 'Ramon van Enk'){
            this.goedkeurderEmail2 = 'ramon.van.enk@windesheim.nl';
        }else if(this.goedkeurderNaam2 == 'Richard Netelbeek'){
            this.goedkeurderEmail2 = 'r.netelbeek@windesheim.nl';
        }else if(this.goedkeurderNaam2 == 'Irene Tiepel'){
            this.goedkeurderEmail2 = 'i.m.f.tiepel@windesheim.nl';
        }else if(this.goedkeurderNaam2 == 'Rikus Marring'){
            this.goedkeurderEmail2 = 'r.marring@windesheim.nl';
        }else if(this.goedkeurderNaam2 == 'Silvia Verkleij'){
            this.goedkeurderEmail2 = 'j.s.a.verkleij@windesheim.nl';
        }else if(this.goedkeurderNaam2 == 'Robert Kremer'){
            this.goedkeurderEmail2 = 'r.kremer@windesheim.nl';
        }else if(this.goedkeurderNaam2 == 'E.J.W. Prins'){
            this.goedkeurderEmail2 = 'esdert.prins@brinks.com';
        }else if(this.goedkeurderNaam2 == 'P. de Jong'){
            this.goedkeurderEmail2 = 'pascal.dejong@brinks.com';
        }else if(this.goedkeurderNaam2 == 'W.J.S. Dieleman'){
            this.goedkeurderEmail2 = 'sander.dieleman@brinks.com';
        }else if(this.goedkeurderNaam2 == 'G. Elings'){
            this.goedkeurderEmail2 = 'garmt.elings@brinks.com';
        }else if(this.goedkeurderNaam2 == 'R.A. Lokollo'){
            this.goedkeurderEmail2 = 'raymon.lokollo@brinks.com';
        }else if(this.goedkeurderNaam2 == 'M. van Renssen'){
            this.goedkeurderEmail2 = 'michael.vanrenssen@brinks.com';
        }else if(this.goedkeurderNaam2 == 'M. Takken'){
            this.goedkeurderEmail2 = 'michael.takken@brinks.com';
        }else if(this.goedkeurderNaam2 == 'L. Been'){
            this.goedkeurderEmail2 = 'lisette.been@brinks.com';
        }else if(this.goedkeurderNaam2 == 'N.G. Krens'){
            this.goedkeurderEmail2 = 'nadine.krens@brinks.com';
        }else if(this.goedkeurderNaam2 == 'O.C. van den Bout'){
            this.goedkeurderEmail2 = 'elroy.vandenbout@brinks.com';
        }else if(this.goedkeurderNaam2 == 'N.E.G. Mastrorocco - Meijerink'){
            this.goedkeurderEmail2 = 'nina.meijerink@brinks.com';
        }else if(this.goedkeurderNaam2 == 'F. Bouman'){
            this.goedkeurderEmail2 = 'frank.bouman@brinks.com';
        }else if(this.goedkeurderNaam2 == 'S.G. Verboom'){
            this.goedkeurderEmail2 = 'stephan.verboom@brinks.com';
        }else if(this.goedkeurderNaam2 == 'M.S. Wiersma'){
            this.goedkeurderEmail2 = 'martijn.wiersma@brinks.com';
        }else if(this.goedkeurderNaam2 == 'R.E. Franssen'){
            this.goedkeurderEmail2 = 'rick.franssen@brinks.com';
        }else if(this.goedkeurderNaam2 == 'C.A.F. Besuijen'){
            this.goedkeurderEmail2 = 'charlotte.besuijen@brinks.com';
        }else if(this.goedkeurderNaam2 == 'L. Antoni'){
            this.goedkeurderEmail2 = 'rens.antoni@brinks.com';
        }else if(this.goedkeurderNaam2 == 'M. Leeflang'){
            this.goedkeurderEmail2 = 'marcel.leeflang@brinks.com';
        }else if(this.goedkeurderNaam2 == 'A.R. Schaafsma'){
            this.goedkeurderEmail2 = 'annerichard.schaafsma@brinks.com';
        }else if(this.goedkeurderNaam2 == 'R.L. van Eijndt'){
            this.goedkeurderEmail2 = 'richard.vaneijndt@brinks.com';
        }else if(this.goedkeurderNaam2 == 'N. Puskas'){
            this.goedkeurderEmail2 = 'natacha.puskas@brinks.com';
        }else if(this.goedkeurderNaam2 == 'M. Meijer'){
            this.goedkeurderEmail2 = 'menno.meijer@brinks.com';
        }else if(this.goedkeurderNaam2 == 'B.J.W. Degenhart'){
            this.goedkeurderEmail2 = 'bart.degenhart@brinks.com';
        }else if(this.goedkeurderNaam2 == 'K. Degenkamp'){
            this.goedkeurderEmail2 = 'kevin.degenkamp@brinks.com';
        }else if(this.goedkeurderNaam2 == 'J. Pafort'){
            this.goedkeurderEmail2 = 'joyce.pafort@brinks.com';
        }else if(this.goedkeurderNaam2 == 'M.H.C. van Ruitenbeek'){
            this.goedkeurderEmail2 = 'marco.vanruitenbeek@brinks.com';
        }else if(this.goedkeurderNaam2 == 'D.P. Kuipers'){
            this.goedkeurderEmail2 = 'dennis.kuipers@brinks.com';
        }else if(this.goedkeurderNaam2 == 'R.P. van der Schaft'){
            this.goedkeurderEmail2 = 'peter.vanderschaft@brinks.com';
        }else if(this.goedkeurderNaam2 == 'N.H.J. van Duinen'){
            this.goedkeurderEmail2 = 'nanko.vanduinen@brinks.com';
        }else if(this.goedkeurderNaam2 == 'M. Nooteboom'){
            this.goedkeurderEmail2 = 'marcel.nooteboom@brinks.com';
        }else if(this.goedkeurderNaam2 == 'B.J. van der Wal'){
            this.goedkeurderEmail2 = 'berend.vanderwal@brinks.com';
        }else if(this.goedkeurderNaam2 == 'M.L. van \'t Erve'){
            this.goedkeurderEmail2 = 'marlous.vanterve@brinks.com';
        }else if(this.goedkeurderNaam2 == 'S. van der Kam'){
            this.goedkeurderEmail2 = 'sybrigje.vanderkam@brinks.com';
        }else if(this.goedkeurderNaam2 == 'E.C. Kerkhoff'){
            this.goedkeurderEmail2 = 'Erik.Kerkhoff@brinks.com';
        }else if(this.goedkeurderNaam2 == 'S. van der Kam'){
            this.goedkeurderEmail2 = 'sybrigje.vanderkam@brinks.com';
        }else if(this.goedkeurderNaam2 == 'J.E. Theunissen'){
            this.goedkeurderEmail2 = 'judith.theunissen@brinks.com';
        }else if(this.goedkeurderNaam2 == 'Y. Klaassens'){
            this.goedkeurderEmail2 = 'yvonne.klaassens@brinks.com';
        }else if(this.goedkeurderNaam2 == 'W. Hernalsteen'){
            this.goedkeurderEmail2 = 'wim.hernalsteen@brinks.com';
        }else if(this.goedkeurderNaam2 == 'B.A. Rodenberg'){
            this.goedkeurderEmail2 = 'bas.rodenberg@brinks.com';
        }else if(this.goedkeurderNaam2 == 'K.E.P. Benoit'){
            this.goedkeurderEmail2 = 'kris.benoit@brinks.com';
        }else if(this.goedkeurderNaam2 == 'A. Rosendaal'){
            this.goedkeurderEmail2 = 'annemaree.rosendaal@brinks.com';
        }else if(this.goedkeurderNaam2 == 'D.A. Lubberts'){
            this.goedkeurderEmail2 = 'alex.lubberts@brinks.com';
        }else if(this.goedkeurderNaam2 == 'E. Haverkamp'){
            this.goedkeurderEmail2 = 'evelien.haverkamp@brinks.com';
        }else if(this.goedkeurderNaam2 == 'P Joris'){
            this.goedkeurderEmail2 = 'peter.joris@brinks.com';
        }else if(this.goedkeurderNaam2 == 'M. Janssen'){
            this.goedkeurderEmail2 = 'miranda.janssen@brinks.com';
        }else if(this.goedkeurderNaam2 == 'D.J. de Jong'){
            this.goedkeurderEmail2 = 'dimitri.dejong@brinks.com';
        }else if(this.goedkeurderNaam2 == 'A.M. Willmes'){
            this.goedkeurderEmail2 = 'ad.willmes@brinks.com';
        }else if(this.goedkeurderNaam2 == 'A.C. Bruijnis'){
            this.goedkeurderEmail2 = 'bram.bruijnis@brinks.com';
        }else if(this.goedkeurderNaam2 == 'J. Asscheman'){
            this.goedkeurderEmail2 = 'hans.asscheman@brinks.com';
        }
        
    }

    handleTekeningsBevoegdeNaamChange(event){
        this.tekeningsBevoegdeNaam = event.detail.value;

        if(this.tekeningsBevoegdeNaam == 'Ramon van Enk'){
            this.tekeningsBevoegdeEmail = 'ramon.van.enk@windesheim.nl';
        }else if(this.tekeningsBevoegdeNaam == 'Richard Netelbeek'){
            this.tekeningsBevoegdeEmail = 'r.netelbeek@windesheim.nl';
        }else if(this.tekeningsBevoegdeNaam == 'Irene Tiepel'){
            this.tekeningsBevoegdeEmail = 'i.m.f.tiepel@windesheim.nl';
        }else if(this.tekeningsBevoegdeNaam == 'Rikus Marring'){
            this.tekeningsBevoegdeEmail = 'r.marring@windesheim.nl';
        }else if(this.tekeningsBevoegdeNaam == 'Silvia Verkleij'){
            this.tekeningsBevoegdeEmail = 'j.s.a.verkleij@windesheim.nl';
        }else if(this.tekeningsBevoegdeNaam == 'Robert Kremer'){
            this.tekeningsBevoegdeEmail = 'r.kremer@windesheim.nl';
        }else if(this.tekeningsBevoegdeNaam == 'E.J.W. Prins'){
            this.tekeningsBevoegdeEmail = 'esdert.prins@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'P. de Jong'){
            this.tekeningsBevoegdeEmail = 'pascal.dejong@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'W.J.S. Dieleman'){
            this.tekeningsBevoegdeEmail = 'sander.dieleman@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'G. Elings'){
            this.tekeningsBevoegdeEmail = 'garmt.elings@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'R.A. Lokollo'){
            this.tekeningsBevoegdeEmail = 'raymon.lokollo@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'M. van Renssen'){
            this.tekeningsBevoegdeEmail = 'michael.vanrenssen@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'M. Takken'){
            this.tekeningsBevoegdeEmail = 'michael.takken@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'L. Been'){
            this.tekeningsBevoegdeEmail = 'lisette.been@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'N.G. Krens'){
            this.tekeningsBevoegdeEmail = 'nadine.krens@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'O.C. van den Bout'){
            this.tekeningsBevoegdeEmail = 'elroy.vandenbout@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'N.E.G. Mastrorocco - Meijerink'){
            this.tekeningsBevoegdeEmail = 'nina.meijerink@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'F. Bouman'){
            this.tekeningsBevoegdeEmail = 'frank.bouman@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'S.G. Verboom'){
            this.tekeningsBevoegdeEmail = 'stephan.verboom@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'M.S. Wiersma'){
            this.tekeningsBevoegdeEmail = 'martijn.wiersma@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'R.E. Franssen'){
            this.tekeningsBevoegdeEmail = 'rick.franssen@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'C.A.F. Besuijen'){
            this.tekeningsBevoegdeEmail = 'charlotte.besuijen@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'L. Antoni'){
            this.tekeningsBevoegdeEmail = 'rens.antoni@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'M. Leeflang'){
            this.tekeningsBevoegdeEmail = 'marcel.leeflang@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'A.R. Schaafsma'){
            this.tekeningsBevoegdeEmail = 'annerichard.schaafsma@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'R.L. van Eijndt'){
            this.tekeningsBevoegdeEmail = 'richard.vaneijndt@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'N. Puskas'){
            this.tekeningsBevoegdeEmail = 'natacha.puskas@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'M. Meijer'){
            this.tekeningsBevoegdeEmail = 'menno.meijer@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'B.J.W. Degenhart'){
            this.tekeningsBevoegdeEmail = 'bart.degenhart@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'K. Degenkamp'){
            this.tekeningsBevoegdeEmail = 'kevin.degenkamp@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'J. Pafort'){
            this.tekeningsBevoegdeEmail = 'joyce.pafort@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'M.H.C. van Ruitenbeek'){
            this.tekeningsBevoegdeEmail = 'marco.vanruitenbeek@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'D.P. Kuipers'){
            this.tekeningsBevoegdeEmail = 'dennis.kuipers@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'R.P. van der Schaft'){
            this.tekeningsBevoegdeEmail = 'peter.vanderschaft@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'N.H.J. van Duinen'){
            this.tekeningsBevoegdeEmail = 'nanko.vanduinen@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'M. Nooteboom'){
            this.tekeningsBevoegdeEmail = 'marcel.nooteboom@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'B.J. van der Wal'){
            this.tekeningsBevoegdeEmail = 'berend.vanderwal@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'M.L. van \'t Erve'){
            this.tekeningsBevoegdeEmail = 'marlous.vanterve@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'S. van der Kam'){
            this.tekeningsBevoegdeEmail = 'sybrigje.vanderkam@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'E.C. Kerkhoff'){
            this.tekeningsBevoegdeEmail = 'Erik.Kerkhoff@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'S. van der Kam'){
            this.tekeningsBevoegdeEmail = 'sybrigje.vanderkam@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'J.E. Theunissen'){
            this.tekeningsBevoegdeEmail = 'judith.theunissen@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'Y. Klaassens'){
            this.tekeningsBevoegdeEmail = 'yvonne.klaassens@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'W. Hernalsteen'){
            this.tekeningsBevoegdeEmail = 'wim.hernalsteen@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'B.A. Rodenberg'){
            this.tekeningsBevoegdeEmail = 'bas.rodenberg@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'K.E.P. Benoit'){
            this.tekeningsBevoegdeEmail = 'kris.benoit@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'A. Rosendaal'){
            this.tekeningsBevoegdeEmail = 'annemaree.rosendaal@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'D.A. Lubberts'){
            this.tekeningsBevoegdeEmail = 'alex.lubberts@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'E. Haverkamp'){
            this.tekeningsBevoegdeEmail = 'evelien.haverkamp@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'P Joris'){
            this.tekeningsBevoegdeEmail = 'peter.joris@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'M. Janssen'){
            this.tekeningsBevoegdeEmail = 'miranda.janssen@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'D.J. de Jong'){
            this.tekeningsBevoegdeEmail = 'dimitri.dejong@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'A.M. Willmes'){
            this.tekeningsBevoegdeEmail = 'ad.willmes@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'A.C. Bruijnis'){
            this.tekeningsBevoegdeEmail = 'bram.bruijnis@brinks.com';
        }else if(this.tekeningsBevoegdeNaam == 'J. Asscheman'){
            this.tekeningsBevoegdeEmail = 'hans.asscheman@brinks.com';
        }
        
    }

    resetValues(){

        this.voorkeursKandidaatCheckbox = null;
        this.voorkeursKandidaatName = null;
        this.voorkeursKandidaatEmail = null;
        this.voorkeursKandidaatTarief = null;
        this.voorkeursKandidaatTel = null;

        this.functieProfiel = null;
        this.belMomentZSM = null;
        this.belMoment = null;
        
        this.functieTitel = null;
        this.functieEisen = null;
        this.kostenPlaats = null;
        this.werkzaamheden = null;
        this.standplaats = null;
        this.uurTarief = null;
        this.aantalUren = null;
        this.startDatum = null;
        this.duurOpdracht = null;
        this.mogelijkheidVerlengen = false;
        this.mogelijkheidOvernemen = null;
        this.duurVerlenging = null;
        this.deadlineCV = null;
        this.aanvulling = null;
    
        this.documentAttachmentIds = [];
        this.documentsAttachment = [];
    
    }
}