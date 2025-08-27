import { LightningElement, api, wire } from 'lwc';
import amountLabel from '@salesforce/label/c.AmountTally';
import onCallServiceLabel from '@salesforce/label/c.On_call_service';
import onCallServicesLabel from '@salesforce/label/c.On_call_services';
import totalLabel from '@salesforce/label/c.Total';

export default class OnCallServiceTotal extends LightningElement {
    // @api timesheetOnCalls;
    services;

    _timesheetOnCalls = null;
    @api get timesheetOnCalls() {
        return this._timesheetOnCalls;
    }
    set timesheetOnCalls(value) {
        this._timesheetOnCalls = value;
    }

    labels = {
        amountLabel: amountLabel,
        onCallServiceLabel: onCallServiceLabel,
        onCallServicesLabel: onCallServicesLabel,
        totalLabel: totalLabel
    };

    // connectedCallback() {
    //     console.log('whad up boi boi');
    //     console.log(JSON.stringify(this.timesheetOnCalls));
    // }
}