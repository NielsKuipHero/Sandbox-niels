import { LightningElement, track, api } from 'lwc';
import expenses from '@salesforce/label/c.Expenses';
import total from '@salesforce/label/c.Total';

/*
    class TimesheetExpenseRow {
        @AuraEnabled public String expenseType;
        @AuraEnabled public Decimal totalExpenses;
        @AuraEnabled public Integer numEntries;
    }

    class TimesheetExpenses {
        @AuraEnabled public Decimal totalExpenses = 0;
        @AuraEnabled public List<TimesheetExpenseRow> expenses;
    }
*/

export default class ExpensesTotal extends LightningElement {
    totalExpenses;
    @track expenses;

    _expensesSummary
    @api get expensesSummary() {
        return _expensesSummary;
    }
    set expensesSummary(val) {
        this._expensesSummary = { ...val };
        this.expenses = this._expensesSummary.expenses;
        this.totalExpenses = this._expensesSummary.totalExpenses;
    }

    labels = {
        title: expenses,
        total: total
    }
}