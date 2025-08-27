import { LightningElement, wire, track, api } from 'lwc';
import getUser from '@salesforce/apex/InhuurPortaalController.getUser';
import handleSendInzetAanmelden from '@salesforce/apex/InhuurPortaalController.sendInzetAanmelden';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import Id from '@salesforce/user/Id';

export default class TestInhuur extends NavigationMixin(LightningElement){

    firstName;
    lastName;
    email;
    phone = '+31';
    geboorteDatum;
    inzetType = 'zzp\'er';

    bureauNaam;
    voornaamContact;
    achternaamContact;
    emailContact;
    telefoonContact = '+31';

    functie;
    showOpdrachtOmschrijvingError = false;
    opdrachtOmschrijving;
    vog;
    vogOpties;
    plaatsWerkzaamheden;
    startDatum;
    eindDatum;
    urenPerWeek;
    tariefBekend;
    uurTarief;
    minimaalUurTarief;
    maximaalUurTarief;
    reiskostenVergoeding = 'Nee';
    kilometerVergoeding = 0.23;
    standaardKilometerVergoeding;
    afspraken;
    bijzonderheden;
 
    grootboekRekening;
    kostenplaats;
    kostendrager;

    goedkeurderNaam1;
    goedkeurderEmail1;
    goedkeurderNaam2;
    goedkeurderEmail2;
    tekeningsBevoegdeNaam;
    tekeningsBevoegdeEmail;

    persoonsGegevensPage = true;
    functiePage = false;
    bureauPage = false;
    kostenplaatsPage = false;
    validatiePage = false;
    goedkeurderPage = false;
    title = 'Persoonsgegevens Inzet';

    user;
    showBekendeLeverancier;
    showVOGOpties;
    showVOGNoodzakelijk;
    uurtariefLabel;
    urenPerWeekLabel;
    showNWZKostenplaatsRequired;
    showKostenPlaatsNotRequired;

    get goedkeurders1(){
        return [
            { label: 'Irene Tiepel', value: 'Irene Tiepel'},
            { label: 'Ramon van Enk', value: 'Ramon van Enk' },
            { label: 'Richard Netelbeek', value: 'Richard Netelbeek'},
            { label: 'Rikus Marring', value: 'Rikus Marring'},
            { label: 'Silvia Verkleij', value: 'Silvia Verkleij'},
            { label: 'Robert Kremer', value: 'Robert Kremer'},
            { label: 'Martijn Loot', value:'Martijn Loot'}
        ];
    }
    get goedkeurders2(){
        return [
            { label: 'Irene Tiepel', value: 'Irene Tiepel'},
            { label: 'Ramon van Enk', value: 'Ramon van Enk' },
            { label: 'Richard Netelbeek', value: 'Richard Netelbeek'},
            { label: 'Rikus Marring', value: 'Rikus Marring'},
            { label: 'Silvia Verkleij', value: 'Silvia Verkleij'},
            { label: 'Robert Kremer', value: 'Robert Kremer'},
            { label: 'Martijn Loot', value:'Martijn Loot'}
        ];
    }
    get goedkeurders3(){
        return [
            { label: 'Irene Tiepel', value: 'Irene Tiepel'},
            { label: 'Ramon van Enk', value: 'Ramon van Enk' },
            { label: 'Richard Netelbeek', value: 'Richard Netelbeek'},
            { label: 'Rikus Marring', value: 'Rikus Marring'},
            { label: 'Silvia Verkleij', value: 'Silvia Verkleij'},
            { label: 'Robert Kremer', value: 'Robert Kremer'},
            { label: 'Martijn Loot', value:'Martijn Loot'}
        ];
    }

    get inzetTypes() {
        return [
            { label: 'zzp\'er', value: 'zzp\'er' },
            { label: 'In dienst bij bureau', value: 'In dienst bij bureau' }
        ];
    }

    get bureauPremadeOptions() {
        return [
            { label: 'Sogeti', value: 'Sogeti' }
        ];
    }

    get VOGOptions() {
        return [
            { label: 'Ja', value: 'Ja' },
            { label: 'Nee', value: 'Nee' }
        ];
    }

    get vogOptieOptions() {
        return [
            { label: '11 – Bevoegdheid hebben tot raadplegen en/of bewerken van systemen', value: '11 – Bevoegdheid hebben tot raadplegen en/of bewerken van systemen' },
            { label: '12 – Met gevoelige/vertrouwelijke informatie omgaan', value: '12 – Met gevoelige/vertrouwelijke informatie omgaan' },
            { label: '13 – Kennis dragen van veiligheidssystemen, controlemechanismen en verificatieprocessen', value: '13 – Kennis dragen van veiligheidssystemen, controlemechanismen en verificatieprocessen' },
            { label: 'N.V.T.', value: 'N.V.T.' }
        ];
    }

    get uurTariefOptions() {
        return [
            { label: 'Ja', value: 'Ja' },
            { label: 'Nee, Hero zal tarief onderhandelen binnen de hieronder opgegeven marges.', value: 'Nee, Hero zal tarief onderhandelen binnen de hieronder opgegeven marges' }
        ];
    }
    
    get reiskostenVergoedingOptions() {
        return [
            { label: 'Ja', value: 'Ja' },
            { label: 'Nee', value: 'Nee' }
        ];
    }

    get grootboekrekeningOptions(){
        return [
            { label: '1572105 - Inhuur t.b.v. activeren', value: '1572105 - Inhuur t.b.v. activeren' },
            { label: '4182100 - PNIL', value: '4182100 - PNIL' },
            { label: '4186100 - PNIL artsen', value: '4186100 - PNIL artsen' },
            { label: '4515301 - Consultancy', value: '4515301 - Consultancy' },
            { label: '4531900 - Advieskosten', value: '4531900 - Advieskosten' }
        ];
    }
    
    get uurTariefOnbekend() {
        if(this.tariefBekend == null || this.tariefBekend == 'Ja'){
            return false;
        }else{
            return true;
        }
    }

    get uurTariefBekend(){
        if(this.tariefBekend == 'Ja'){
            return true;
        }else{
            return false;
        }
    }
        
    get metReiskostenVergoeding() {
        if(this.reiskostenVergoeding == null || this.reiskostenVergoeding == 'Nee'){
            return false;
        }else{
            return true;
        }
    }

    get viaBureau(){
        if(this.inzetType == null || this.inzetType == 'zzp\'er'){
            return false;
        }else{
            return true;
        }
    }

    @wire(getUser, {userId: Id })
    wiredUser(result) {
        if (result.data) {
               this.user = result.data;
               this.setCompanySpecificValues(this.user.AccountName__c);
        } else if (result.error) {
            console.log('Error: ' + result.error.body.message);
        }
    }

    setCompanySpecificValues(accountName){
        switch(accountName) {
            case 'Stichting Noordwest Ziekenhuisgroep':
                this.showBekendeLeverancier = false;
                this.showVOGOpties = false;
                this.showVOGNoodzakelijk = true;
                this.urenPerWeekLabel = 'Uren per week (Mag ook 0 uren/op afroep zijn)';
                this.uurtariefLabel = 'Uurtarief (Excl. BTW, Incl. 1,- Hero fee)';
                this.showGoedkeurderPage = false;
                this.showNWZKostenplaatsRequired = true;
                this.showKostenPlaatsNotRequired = false;
            break;
            case 'Hogeschool Windesheim':
                this.showBekendeLeverancier = true;
                this.showVOGOpties = true;
                this.showVOGNoodzakelijk = false;
                this.urenPerWeekLabel = 'Uren per week';
                this.uurtariefLabel = 'Uurtarief (Excl. BTW, Excl. 1,- Hero fee)';
                this.showGoedkeurderPage = true;
                this.showNWZKostenplaatsRequired = false;
                this.showKostenPlaatsNotRequired = true;
            break;
        }
    }
    handleSend(event){
        var bureaugegevens = '{ "bureauNaam":"'+  this.bureauNaam + '", "voornaamContact":"'+  this.voornaamContact + '", "achternaamContact":"'+  this.achternaamContact + '", "emailContact":"'+  this.emailContact + '", "telefoonContact":"'+  this.telefoonContact + '"}';
        handleSendInzetAanmelden({firstName: this.firstName, lastName: this.lastName, geboorteDatum:this.geboorteDatum, email: this.email, phone: this.phone, bureauInfo: bureaugegevens,
            inzetType: this.inzetType, functie: this.functie, vog: this.vog, vogOpties: JSON.stringify(this.vogOpties), plaatsWerkzaamheden: this.plaatsWerkzaamheden, startDatum: this.startDatum, 
            eindDatum: this.eindDatum, urenPerWeek: this.urenPerWeek, tariefBekend: this.tariefBekend, uurTarief: this.uurTarief,
            minimaalUurTarief: this.minimaalUurTarief, maximaalUurTarief: this.maximaalUurTarief, 
            reiskostenVergoeding: this.reiskostenVergoeding, kilometerVergoeding: this.kilometerVergoeding, 
            afspraken: this.afspraken, bijzonderheden: this.bijzonderheden, grootboekRekening: this.grootboekRekening, 
            kostenplaats: this.kostenplaats, kostendrager: this.kostendrager,goedkeurderNaam1: this.goedkeurderNaam1,
            goedkeurderEmail1: this.goedkeurderEmail1, goedkeurderNaam2: this.goedkeurderNaam2, goedkeurderEmail2: 
            this.goedkeurderEmail2, tekeningsBevoegdeNaam: this.tekeningsBevoegdeNaam,
            tekeningsBevoegdeEmail: this.tekeningsBevoegdeEmail, showGoedkeurderPage: this.showGoedkeurderPage, showNWZKostenplaatsRequired: this.showNWZKostenplaatsRequired,
            u: this.user})
       .then(result => {
            console.log(result);
            this.template.querySelectorAll('lightning-input').forEach(element => {
                if(element.type === 'checkbox' || element.type === 'checkbox-button'){
                  element.checked = false;
                }else{
                  element.value = null;
                }      
              });
            this.resetValues();

            this.validatiePage = false;
            this.thankYouPage = true;
            this.title = 'Dankjewel!';

            const evt = new ShowToastEvent({
                title: 'Aanmelding succesvol verstuurd!',
                message: 'Er is een email verzonden naar uw inbox',
                variant: 'success'
            });
            this.dispatchEvent(evt);
       });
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

    //Persoonsgegevenspagina
    handleVolgendePersoonsGegevens(event){
        if(this.isInputValid('.validatePersoonsgegevens')){
            if(this.inzetType == null || this.inzetType == 'zzp\'er'){
                this.inzetType = 'zzp\'er';
                this.persoonsGegevensPage = false;
                this.functiePage = true;
                this.title = 'Functiegegevens';
            }
        }
    }

    //Bureaupagina
    handleVolgendeBureau(event){
        if(this.isInputValid('.validateBureau')){
            this.bureauPage = false;
            this.persoonsGegevensPage = false;
            this.functiePage = true;
            this.title = 'Functiegegevens';
        }
    }

    handleVorigeBureau(event){
        this.bureauPage = false;
        this.persoonsGegevensPage = true;
        this.title = 'Persoonsgegevens Inzet';
    }

    //Functiepagina
    handleVolgendeFunctie(event){
        if(this.inzetType == 'zzp\'er' && !this.opdrachtOmschrijving){
            this.showOpdrachtOmschrijvingError = true;
        }else{
            this.showOpdrachtOmschrijvingError = false;
            if(this.isInputValid('.validateFunctie')){
                if(this.showGoedkeurderPage){
                    this.functiePage = false;
                    this.goedkeurderPage = true;
                    this.title = 'Contactpersonen';
                }else{
                    this.functiePage = false;
                    this.kostenplaatsPage = true;
                    this.title = 'Administratie';
                }
            }
        }
    }

    handleVorigeFunctie(event){
        this.functiePage = false;
        if(this.viaBureau){
            this.persoonsGegevensPage = true;
            this.bureauPage = true;
        }else{
            this.persoonsGegevensPage = true;
        }
        this.title = 'Persoonsgegevens Inzet'    
    }

    handleVolgendeGoedkeurder(event){
        if(this.isInputValid('.validateGoedkeurder')){
            this.goedkeurderPage = false;
            this.kostenplaatsPage = true;
            this.title = 'Administratie';
        }
    }

    handleVorigeGoedkeurder(event){
        this.functiePage = true;
        this.goedkeurderPage = false;
        this.title = 'Functiegegevens'    
    }

    handleVolgendeKostenplaats(event){
        if(this.isInputValid('.validateKostenplaats')){
            this.kostenplaatsPage = false;
            this.validatiePage = true;
            this.title = 'Controleer je ingevoerde gegevens';
        }
    }

    handleVorigeKostenplaats(event){
        if(this.showGoedkeurderPage){
            this.kostenplaatsPage = false;
            this.goedkeurderPage = true;
            this.title = 'Contactpersonen';
        }else{
            this.kostenplaatsPage = false;
            this.functiePage = true;
            this.title = 'Functiegegevens';
        }

    }

    handleBackToHome(event){
        this[NavigationMixin.Navigate]({
            type: 'standard__webPage',
            attributes: {
                url: '/'
            }
        })
    }

    handleBackToAanmelden(event){
        this.thankYouPage = false;
        this.persoonsGegevensPage = true;
        this.title = 'Persoonsgegevens Inzet';
    }

    //Validatiepagina
    handleVorigeValidatie(event){
        this.kostenplaatsPage = true;
        this.validatiePage = false;
        this.title = 'Administratie';
    }

    //Persoonsgegevenspagina
    handleFirstNameChange(event){
        this.firstName = event.detail.value;
    }
    handleLastNameChange(event){
        this.lastName = event.detail.value;
    }
    handleEmailChange(event){
        this.email = event.detail.value;
    }
    handlePhoneChange(event){
        this.phone = event.detail.value;
    }
    handleGeboorteDatumChange(event){
        this.geboorteDatum = event.detail.value;
    }
    handleInzetTypeChange(event){
        this.inzetType = event.detail.value;
        if(this.inzetType == null || this.inzetType == 'zzp\'er'){
            this.bureauPage = false;
            this.title = 'Persoonsgegevens';
        }else{
            this.persoonsGegevensPage = true;
            this.bureauPage = true;
            this.title = 'Inzetgegevens';
        }
    }

    //Bureaupagina
    handleBureauPremade(event){
        var leverancier = event.detail.value;
        if(leverancier == 'Sogeti'){
            this.bureauNaam = 'Sogeti';
            this.voornaamContact = 'Alois';
            this.achternaamContact = 'Sikosek';
            this.emailContact = 'alois.sikosek@sogeti.com';
            this.telefoonContact = '06 30651526';
        }
    }
    handleBureauNaamChange(event){
        this.bureauNaam = event.detail.value;
    }
    handleVoornaamContactpersoonChange(event){
        this.voornaamContact = event.detail.value;
    }
    handleAchternaamCcontactpersoonChange(event){
        this.achternaamContact = event.detail.value;
    }
    handleEmailadresontactpersoonChange(event){
        this.emailContact = event.detail.value;
    }
    handleTelefoonContactpersoonChange(event){
        this.telefoonContact = event.detail.value;
    }

    //Functiepagina
    handleFunctieChange(event){
        this.functie = event.detail.value;
    }
    handleOpdrachtOmschrijvingChange(event){
        this.opdrachtOmschrijving = event.detail.value;
    }
    handleVOGChange(event){
        this.vog = event.detail.value;
    } 
    handleVOGOptieChange(event){
        this.vogOpties = event.detail.value;
    }
    handlePlaatsVanWerkzaamhedenChange(event){
        this.plaatsWerkzaamheden = event.detail.value;
    }
    handleStartDatumChange(event){
        this.startDatum = event.detail.value;
    }
    handleEindDatumChange(event){
        this.eindDatum = event.detail.value;
    }
    handleUrenPerWeekChange(event){
        this.urenPerWeek = event.detail.value;
    }
    handleUurTariefBekendChange(event){
        this.tariefBekend = event.detail.value;
    }
    handleUurTariefChange(event){
        this.uurTarief = event.detail.value;
    }
    handleMinimaalUurTariefChange(event){
        this.minimaalUurTarief = event.detail.value;
    }
    handleMaximaalUurTariefChange(event){
        this.maximaalUurTarief = event.detail.value;
    }
    handleReiskostenVergoedingChange(event){
        this.reiskostenVergoeding = event.detail.value;
        if(this.reiskostenVergoeding == 'Ja'){
            this.standaardKilometerVergoeding = 0.21;
        }else{
            this.standaardKilometerVergoeding = null;
        }
    }
    handleKilometerVergoedingChange(event){
        this.kilometerVergoeding = event.detail.value;
    }
    handleAfsprakenChange(event){
        this.afspraken = event.detail.value;
    }
    handleBijzonderhedenChange(event){
        this.bijzonderheden = event.detail.value;
    }

    //NWZ Pagina
    handleGrootboekrekeningChange(event){
        this.grootboekRekening = event.detail.value;
    }
    handleKostenplaatsChange(event){
        this.kostenplaats = event.detail.value;
    }
    handleKostendragerChange(event){
        this.kostendrager = event.detail.value;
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
        }else if(this.goedkeurderNaam1 == 'Martijn Loot'){ 
            this.goedkeurderEmail1 = 'm.loot@windesheim.nl';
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
        }else if(this.goedkeurderNaam1 == 'Martijn Loot'){ 
            this.goedkeurderEmail2 = 'm.loot@windesheim.nl';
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
        }else if(this.goedkeurderNaam1 == 'Martijn Loot'){ 
            this.tekeningsBevoegdeEmail = 'm.loot@windesheim.nl';
        }
    }

    resetValues(){
        this.firstName = null;
        this.lastName = null;
        this.email = null;
        this.phone ='+31';
        this.inzetType = 'zzp\'er';

        this.bureauNaam = null;
        this.voornaamContact = null;
        this.achternaamContact = null;
        this.emailContact = null;
        this.telefoonContact = '+31';

        this.functie = null;
        this.opdrachtOmschrijving = null;
        this.vog = null;
        this.vogOpties = null;
        this.plaatsWerkzaamheden = null;
        this.startDatum = null;
        this.eindDatum = null;
        this.urenPerWeek = null;
        this.uurTarief = null;
        this.tariefBekend = null;
        this.minimaalUurTarief = null;
        this.maximaalUurTarief = null;
        this.reiskostenVergoeding = null;
        this.kilometerVergoeding = 0.21;
        this.standaardKilometerVergoeding = 0.21;
        this.afspraken = null;
        this.bijzonderheden = null;
        
        this.goedkeurderNaam1 = null;
        this.goedkeurderEmail1 = null;
        this.goedkeurderNaam2 = null;
        this.goedkeurderEmail2 = null;
        this.tekeningsBevoegdeNaam = null;
        this.tekeningsBevoegdeEmail = null;

        this.grootboekRekening = null;
        this.kostenplaats = null;
        this.kostendrager = null;
    }
}