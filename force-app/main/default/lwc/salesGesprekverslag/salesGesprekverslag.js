import { LightningElement, track, api } from 'lwc';
import bereikenLabel from '@salesforce/label/c.SalesgesprekBereikenLabel';
import probleemDefinitieLabel from '@salesforce/label/c.SalesgesprekProbleemDefinitieLabel';
import wityLabel from '@salesforce/label/c.SalesgesprekWITYLabel';
import dmuLabel from '@salesforce/label/c.SalesgesprekDMULabel';
import wityOptions from '@salesforce/label/c.SalesgesprekWITYVelden';
import { CloseActionScreenEvent } from 'lightning/actions';
import saveGesprek from '@salesforce/apex/SalesgesprekVerslagController.handleSaveGesprek';
import apexSearch from '@salesforce/apex/SalesgesprekVerslagController.search';

export default class SalesGesprekverslag extends LightningElement {
    title = 'MSP Sales Gespreksverslag';

    bereiken = '';
    probleemDefinitie = '';
    decisionMakingUnit = '';
    wityNotes = '';
    notitie = '';
    wityInvuller = '';
    firstSelected = false;
    secondSelected = false;
    thirdSelected = false;
    fourthSelected = false;
    fifthSelected = false;
    showError = false;

    firstSelectedId;
    secondSelectedId;
    thirdSelectedId;

    firstSelectedName;
    secondSelectedName;
    thirdSelectedName;

    probleemDefinitieLabel = probleemDefinitieLabel;
    salesgesprekPage = true;
    newWityPage = false;

    bereikenError = false;
    probleemDefinitieError = false;
    decisionMakingUnitError = false;

    @track mapData = [];
    mapDataTemp = [];
    
    saveData;
    witys = [];

    @api recordId;

    get options() {
        return [
            { label: '1', value: 1 },
            { label: '2', value: 2 },
            { label: '3', value: 3 },
            { label: '4', value: 4 },
            { label: '5', value: 5 }
        ];
    }

    handleSearch(event) {
        const lookupElement = event.target;
        apexSearch(event.detail)
            .then(results => {
                lookupElement.setSearchResults(results);
            })
            .catch(error => {
                // TODO: handle error
            });
    }

    handleSaveGesprek(event){
        if(this.isInputValid('.validateGesprek') && this.bereiken != '' && this.probleemDefinitie != '' && this.decisionMakingUnit != ''){
            saveGesprek({witys: JSON.stringify(this.witys), bereiken: this.bereiken, 
                probleemDefinitie: this.probleemDefinitie, decisionMakingUnit: this.decisionMakingUnit, notitie: this.notitie, wityNote: this.wityNotes,
                firstContactId: this.firstSelectedId, secondContactId: this.secondSelectedId, thirdContactId: this.thirdSelectedId,
                firstContactName: this.firstSelectedName, secondContactName: this.secondSelectedName, thirdContactName: this.thirdSelectedName,
                recordId: this.recordId})
            .then(result => {
                eval("$A.get('e.force:refreshView').fire();");
                this.closeAction();
            });
        }else{
            this.bereikenError = true;
            this.probleemDefinitieError = true;
            this.decisionMakingUnitError = true;
        }
    }

    closeAction() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }

    handleSaveWITY(event){
        if(this.isInputValid('.validateWity') && this.firstSelected && this.secondSelected && this.thirdSelected && this.fourthSelected && this.fifthSelected){
            this.showError = false;
            var thiswity = {id: 0, name: '', first: '', second: '' , third: '', fourth: '' , fifth: ''};
            this.mapData.forEach(row =>{
                if(row.value == 1){
                    thiswity.first = row.key;
                }else if(row.value == 2){
                    thiswity.second = row.key;
                }else if(row.value == 3){
                    thiswity.third = row.key;
                }else if(row.value == 4){
                    thiswity.fourth = row.key;
                }else if(row.value == 5){
                    thiswity.fifth = row.key;
                }          
            });
            thiswity.id = this.witys.length;
            thiswity.name = this.wityInvuller;
            this.witys.push(thiswity);

            this.salesgesprekPage = true;
            this.newWityPage = false;

            this.title = 'MSP Sales Gespreksverslag';
            this.wityInvuller = '';
            this.mapData = [];
            this.prepareMap();
        }else{
            this.showError = true;
        }
    }

    renderedCallback() {
        if(this.template.querySelector('.assistingTextBereiken') != null){
            this.template.querySelector('.assistingTextBereiken').innerHTML = bereikenLabel;
        }
        if(this.template.querySelector('.assistingTextProbleemDefinitie') != null){
            this.template.querySelector('.assistingTextProbleemDefinitie').innerHTML = probleemDefinitieLabel;
        }
        if(this.template.querySelector('.assistingTextWITY') != null){
            this.template.querySelector('.assistingTextWITY').innerHTML = wityLabel;
        }
        if(this.template.querySelector('.assistingTextDecisionMakingUnit') != null){
            this.template.querySelector('.assistingTextDecisionMakingUnit').innerHTML = dmuLabel;
        }
        if(this.mapData.length == 0){
            this.prepareMap();
        }
    }

    prepareMap(){
        var wityOptionsList = wityOptions.split(',');
        var idCounter = 1;
        wityOptionsList.forEach(option =>{
            this.mapData.push({id:idCounter, key: option, value:0});
            idCounter ++;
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

    handleChange(event){
        const selectedOption = parseInt(event.detail.value);

        if(selectedOption == 1){
            this.firstSelected = true;
        }else if(selectedOption== 2){
            this.secondSelected = true;
        }else if(selectedOption == 3){
            this.thirdSelected = true;
        }else if(selectedOption == 4){
            this.fourthSelected = true;
        }else if(selectedOption == 5){
            this.fifthSelected = true;
        }

        const selectedKey = event.target.id.substring(0, event.target.id.indexOf("-"));
        this.mapDataTemp = [];
        this.mapData.forEach(row =>{
            if(row.value == selectedOption){
                this.mapDataTemp.push({id:row.id, key: row.key, value:0});
            }else if(row.id == selectedKey){
                this.mapDataTemp.push({id:row.id, key: row.key, value:selectedOption});
            }else{
                this.mapDataTemp.push({id:row.id, key: row.key, value:row.value});
            }
        });
        this.mapData = this.mapDataTemp;
    }

    handleNieuweWity(event){
        this.salesgesprekPage = false;
        this.newWityPage = true;
        this.title = 'What\'s important to you?';
    }
    handleVorigeWity(event){
        this.salesgesprekPage = true;
        this.newWityPage = false;
        this.title = 'MSP Sales Gespreksverslag';
        this.wityInvuller = '';
        this.mapData = [];
        this.prepareMap();
    }

    handleLookupSelectionChangeFirstContact(event){
        this.firstSelectedId = event.target.getSelection()[0].id;
        this.firstSelectedName = event.target.getSelection()[0].title;
    }

    handleLookupSelectionChangeSecondContact(event){
        this.secondSelectedId = event.target.getSelection()[0].id;
        this.secondSelectedName = event.target.getSelection()[0].title;
    }

    handleLookupSelectionChangeThirdContact(event){
        this.thirdSelectedId = event.target.getSelection()[0].id;
        this.thirdSelectedName = event.target.getSelection()[0].title;
    }

    handleWityInvullerChange(event){
        this.wityInvuller = event.detail.value;
    }

    handleBereikenChange(event){
        this.bereiken = event.detail.value;
    }

    handleNotitieChange(event){
        this.notitie = event.detail.value;
    }

    handleProbleemDefinitieChange(event){
        this.probleemDefinitie = event.detail.value;
    }

    handleDecisionMakingUnitChange(event){
        this.decisionMakingUnit = event.detail.value;
    }
    handleWityNotesChange(event){
        this.wityNotes = event.detail.value;
    }
}