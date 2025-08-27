import { LightningElement, track, api, wire } from 'lwc';
import getWrapper from '@salesforce/apex/ContactGespreksverslagController.getWrapper';
import save from '@salesforce/apex/ContactGespreksverslagController.handleSave';
import { CloseActionScreenEvent } from 'lightning/actions';
import { getRecordNotifyChange } from 'lightning/uiRecordApi';


export default class ContactGespreksverslag extends LightningElement {
    @api recordId;
    @track nieuwsbrief = true;

    contactName;
    note;
    contactType;
    fanVanAZ;
    fanVanAndereClub;
    taakVoorSalesSupport = false;
    loading = false;
    
    wrapper;

    get contactTypeOptions() {
        return [
            { label: 'Heet', value: 'Heet' },
            { label: 'Warm', value: 'Warm' },
            { label: 'Lauw', value: 'Lauw' },
            { label: 'Koud', value: 'Koud' }
        ];
    }

    get fanVanAZOptions() {
        return [
            { label: 'Superfan', value: 'Superfan' },
            { label: 'Een keertje mee', value: 'Een keertje mee' },
            { label: 'Geen interesse', value: 'Geen interesse' }
        ];
    }

    get fanVanAndereClubOptions() {
        return [
            { label: 'Geen', value: 'Geen' },
            { label: 'Ajax', value: 'Ajax' },
            { label: 'Excelsior', value: 'Excelsior' },
            { label: 'FC Emmen', value: 'FC Emmen' },
            { label: 'FC Groningen', value: 'FC Groningen' },
            { label: 'FC Twente', value: 'FC Twente' },
            { label: 'FC Utrecht', value: 'FC Utrecht' },
            { label: 'FC Volendam', value: 'FC Volendam' },
            { label: 'Feyenoord', value: 'Feyenoord' },
            { label: 'Fortuna Sittard', value: 'Fortuna Sittard' },
            { label: 'Go Ahead Eagles', value: 'Go Ahead Eagles' },
            { label: 'N.E.C.', value: 'N.E.C.' },
            { label: 'PSV', value: 'PSV' },
            { label: 'RKC Waalwijk', value: 'RKC Waalwijk' },
            { label: 'sc Cambuur', value: 'sc Cambuur' },
            { label: 'sc Heerenveen', value: 'sc Heerenveen' },
            { label: 'Sparta Rotterdam', value: 'Sparta Rotterdam' },
            { label: 'Vitesse', value: 'Vitesse' }
        ];
    }

    @wire(getWrapper, {recordId: '$recordId'})
        wiredWrapper(result) {
            if(result){
                this.refreshView = result;
                if (result.data) {
                    this.wrapper = result.data;
                    this.contactType = this.wrapper.contactType;
                    this.nieuwsbrief = this.wrapper.nieuwsbrief;
                    this.fanVanAZ = this.wrapper.fanVanAZ;
                    this.contactName = this.wrapper.contactName;
                    this.fanVanAndereClub = this.wrapper.fanVanAndereClub;
                } else if (result.error) {
            }
        }
    }

    handleSave(){
        this.loading = true;
        save({contactId: this.recordId, note: this.note, contactType: this.contactType, fanVanAZ: this.fanVanAZ, 
            fanVanAndereClub: this.fanVanAndereClub, nieuwsbrief: this.nieuwsbrief, taakVoorSalesSupport: this.taakVoorSalesSupport})
        .then(result => {
            this.loading = false;
            this.dispatchEvent(new CloseActionScreenEvent());
            getRecordNotifyChange([{recordId: this.recordId}]);
            //window.location.reload();
        })
    }

    changeToggle(event){
        this.nieuwsbrief = !this.nieuwsbrief;
    }

    changeTaakVoorSalesSupport(event){
        this.taakVoorSalesSupport = !this.taakVoorSalesSupport;
    }

    handleContactTypeChange(event){
        this.contactType = event.detail.value;
    }

    handleNoteChange(event){
        this.note = event.detail.value;
    }

    handleFanVanAZChange(event){
        this.fanVanAZ = event.detail.value;
    }

    handleFanVanAndereClubChange(event){
        this.fanVanAndereClub = event.detail.value;
    }
}