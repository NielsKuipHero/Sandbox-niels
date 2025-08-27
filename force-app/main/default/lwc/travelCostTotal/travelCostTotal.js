import { LightningElement, api, wire } from 'lwc';
import getTravelCost from '@salesforce/apex/TimesheetSummaryController.getTravelCost'
import numDays from '@salesforce/label/c.Days';
import kmPerDay from '@salesforce/label/c.Km_day';
import totalKms from '@salesforce/label/c.Total_km';
import compensationKm from '@salesforce/label/c.Compensation_km';
import total from '@salesforce/label/c.Total';
import travelComp from '@salesforce/label/c.Travel_compensation';

/* 
	class TravelCost {
		@AuraEnabled public Integer numDays;
		@AuraEnabled public Decimal kilometersPerDay;
		@AuraEnabled public Decimal totalKilometers;
		@AuraEnabled public Decimal compensationPerKilometer;
		@AuraEnabled public Decimal totalCompensation;
	}
*/

export default class TravelCostTotal extends LightningElement {
	@api standardTravelExpenses;

	labels = {
		numDays: numDays,
		kmPerDay: kmPerDay,
		totalKms: totalKms,
		compensationKm: compensationKm,
		total: total,
		travelComp: travelComp
	};
}