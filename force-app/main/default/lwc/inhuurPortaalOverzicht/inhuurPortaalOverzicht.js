import { LightningElement, wire, track, api } from 'lwc';
import getProjecten from '@salesforce/apex/InhuurPortaalController.getProjectRelatedToUser';
import updateProject from '@salesforce/apex/InhuurPortaalController.updateProject';
import Id from '@salesforce/user/Id';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';

export default class InhuurPortaalOverzicht extends LightningElement {
    
    projects;
    placements;

    selectedPlacementId;
    selectedPlacement;

    showSelecteerProjectError = false;
    verlengError = false;
    disableBeeindig = false;

    minimaleVerlengDatum;

    eindDatumNieuw;
    aantalUrenNieuw;
    comment;
    werkelijkeEindDatumNieuw;

    verlengModal;
    wijzigModal;
    beeindigModal;

    refreshView;
    loading;

    @wire(getProjecten, {userId: Id })
    wiredProject(result) {
        this.refreshView = result;
        if (result.data) {
            console.log('Fetching data');
            this.placements = result.data.nplacements;
        } else if (result.error) {
            console.log('Error: ' + result.error.body.message);
        }
    }
    
    submitVerlenging(){
        if(this.isInputValid('.validateVerlenging')){
            console.log('submitverlenging')

            if(this.eindDatumNieuw != this.selectedPlacement.Expected_end_date__c){
                this.loading = true;
                try{
                    updateProject({placementSelected: this.selectedPlacement, verlengNaarDatum: this.eindDatumNieuw, typeOfUpdate:'verleng', userId: Id})
                    .then(result => {
                        const evt = new ShowToastEvent({
                            title: 'Verlengingsaanvraag verstuurd!',
                            message: 'Er is een confirmatie verzonden naar uw email',
                            variant: 'success'
                        });
                        this.dispatchEvent(evt);
                        this.resetValues()
                    })
                }catch(error){
                    console.log('## error in submitting: ' + JSON.stringify(error));
                    const evt = new ShowToastEvent({
                        title: 'Verlengingsaanvraag mislukt',
                        message: 'Neem alstublieft contact op met Hero om het probleem te verhelpen',
                        variant: 'error'
                    });
                    this.dispatchEvent(evt);
                }
            }else{
                this.verlengError = true
            }
        }
    }

    submitWijziging(){
        if(this.isInputValid('.validateWijziging')){
            this.loading = true;
            try{
                updateProject({placementSelected: this.selectedPlacement, typeOfUpdate:'wijzig', comment:this.comment, nieuwAantalUren: this.aantalUrenNieuw, userId: Id})
                .then(result => {
                    const evt = new ShowToastEvent({
                        title: 'Wijzigingsaanvraag verstuurd!',
                        message: 'Er is een confirmatie verzonden naar uw email',
                        variant: 'success'
                    });
                    this.dispatchEvent(evt);
                    this.resetValues()
                })
            }catch(error){
                console.log('## error in submitting: ' + JSON.stringify(error));
                const evt = new ShowToastEvent({
                    title: 'Wijzigingsaanvraag mislukt',
                    message: 'Neem alstublieft contact op met Hero om het probleem te verhelpen',
                    variant: 'error'
                });
                this.dispatchEvent(evt);
            }
        }
    }

    submitBeeindiging(){
        if(this.isInputValid('.validateBeeindig')){
            this.loading = true;
            try{
                updateProject({placementSelected: this.selectedPlacement, typeOfUpdate: 'beeindig', werkelijkeEindDatum: this.werkelijkeEindDatumNieuw, userId: Id})
                .then(result => {
                    const evt = new ShowToastEvent({
                        title: 'Beëindigingsaanvraag verstuurd!',
                        message: 'Er is een confirmatie verzonden naar uw email',
                        variant: 'success'
                    });
                    this.dispatchEvent(evt);
                    this.resetValues();
                })
            }catch(error){
                console.log('## error in submitting: ' + JSON.stringify(error));
                const evt = new ShowToastEvent({
                    title: 'Beëindigingsaanvraag mislukt',
                    message: 'Neem alstublieft contact op met Hero om het probleem te verhelpen',
                    variant: 'error'
                });
                this.dispatchEvent(evt);
            }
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

    resetValues(){
        this.loading = false;
        this.beeindigModal = false;
        this.wijzigModal = false;
        this.verlengModal = false;
        this.selectedPlacement = null;
        this.selectedPlacementId = null;
        this.showSelecteerProjectError = false;
        this.template.querySelectorAll('[type="radio"]').forEach(element => {
            element.checked = false;
        });
      
        refreshApex(this.refreshView);
    }

    handleRadioClick(event){
        this.showSelecteerProjectError = false;
        this.selectedPlacementId = event.target.value;
        this.placements.forEach(pl =>{
            if(pl.Id == this.selectedPlacementId){
                this.selectedPlacement = pl;
                this.eindDatumNieuw = pl.Expected_end_date__c;
                this.aantalUrenNieuw = pl.Hours__c;
                if(pl.End_date__c != null){
                    this.disableBeeindig = true;
                }else{
                    this.disableBeeindig = false;
                }
            }
        });
    }

    handleEinddatumChange(event){
        this.eindDatumNieuw = event.detail.value;
    }

    handleNieuwAantalUrenChange(event){
        this.aantalUrenNieuw = event.detail.value;
    }
    
    handleCommentChange(event){
        this.comment = event.detail.value;
    }

    handleWerkelijkeEinddatumChange(event){
        this.werkelijkeEindDatumNieuw = event.detail.value;
    }

    handleVerleng(){
        if(this.selectedPlacement != null){
            this.verlengModal = true;
        }else{
            this.showSelecteerProjectError = true;
        }
    }

    handleWijzig(){
        if(this.selectedPlacement != null){
            this.wijzigModal = true;
        }else{
            this.showSelecteerProjectError = true;
        }
    }

    handleBeeindig(){
        if(this.selectedPlacement != null){
            this.beeindigModal = true;
        }else{
            this.showSelecteerProjectError = true;
        }
    }

    closeVerlengModal() {
        this.verlengModal = false;
    }

    closeWijzigModal() {
        this.wijzigModal = false;
    }

    closeBeeindigModal() {
        this.beeindigModal = false;
    }
}