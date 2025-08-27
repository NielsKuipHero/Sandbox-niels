import { LightningElement, api, wire, track } from 'lwc';
import {subscribe, unsubscribe, onError, setDebugFlag, isEmpEnabled} from 'lightning/empApi';
import { refreshApex } from '@salesforce/apex';
import getPicklistValues from '@salesforce/apex/OppBannerController.getPicklistValues';
import updateStep from '@salesforce/apex/OppBannerController.updateStep';

export default class OppBannerMSP extends LightningElement {
    @api recordId; 
    picklistValues;
    selectedValue;
    currentValue;
    buttonLabel = 'Mark Step as Complete';
    loading = false;
    showErrorMessage = false;
    errorMessage = '';

    
    channelName = '/event/Opportunity_Update_Stap__e';
    subscription = {};


    @wire(getPicklistValues, {oppId: '$recordId' })
    wiredPicklistValues(result) {
    this.refreshView = result;
    this.handleSubscribe();
        if (result.data) {
            this.picklistValues = result.data.options;
            this.disableButton = result.data.lastStep;
            this.buttonOriginallyDisabled = result.data.lastStep;
            this.picklistValues.forEach((value) => {
                if(value.iscurrent == true){
                    this.selectedValue = value.name;
                    this.currentValue = value.name;
                }
            });
        } else if(result.error) {
            console.log(result.error);
        }
    }
    handleSubscribe() {
        // Callback invoked whenever a new event message is received
        const messageCallback = (response) => {
            console.log('New message received : ', JSON.stringify(response));
            if(response.data.payload.Opportunity_Id__c == this.recordId){
                refreshApex(this.refreshView);
                this.loading = false;
            }
            // Response contains the payload of the new message received
        };

        // Invoke subscribe method of empApi. Pass reference to messageCallback
        subscribe(this.channelName, -1, messageCallback).then(response => {
            // Response contains the subscription information on successful subscribe call
            console.log('Successfully subscribed to : ', JSON.stringify(response.channel));
            this.subscription = response;
        });
    }

    selectValue(event){
        var id = event.currentTarget.id.slice(0, event.currentTarget.id.lastIndexOf("-"));
        let newPicklistValues = JSON.parse(JSON.stringify(this.picklistValues));
        var foundValue = false;
        newPicklistValues.forEach((value) => {
            if(value.id == id){
                foundValue = true;
                this.selectedValue = value.name;
                value.isactive = true;
                if(this.selectedValue == this.currentValue){
                    this.buttonLabel = 'Mark Step as Complete';
                    if(this.buttonOriginallyDisabled){
                        this.disableButton = true;
                    }
                }else{
                    this.disableButton = false;
                    this.buttonLabel = 'Select as current Step';
                }
            }else{
                value.isactive = false;
            }
        });
        this.picklistValues = newPicklistValues;
    }

    onButtonPress(event){
        this.loading = true;
        if(this.selectedValue == this.currentValue){
            var pickNext = false;
            this.picklistValues.forEach((value) => {
                if(pickNext == true){
                    this.selectedValue = value.name;
                    pickNext = false;
                }
                if(value.name == this.currentValue){
                    pickNext = true;
                }
            });
        }
        updateStep({oppId: this.recordId, selectedStepName: this.selectedValue})
        .then(result=>{
            this.buttonLabel = 'Mark Step as Complete';
            if(result = 'RefreshAll'){
                eval("$A.get('e.force:refreshView').fire();");
            }
            this.showErrorMessage = false;
            this.errorMessage = '';
            this.loading = false;

        }).catch(error => {
            this.showErrorMessage = true;
            this.errorMessage = error.body.message;
            this.loading = false;
        });
    }
}