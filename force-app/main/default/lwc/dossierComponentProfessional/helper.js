import dossierComponentLabel from '@salesforce/label/c.Dossier_component';
import nameLabel from '@salesforce/label/c.Name';
import submit from '@salesforce/label/c.Submit';
import recall from '@salesforce/label/c.Recall';
import submitAll from '@salesforce/label/c.Submit_all';
import StatusLabel from '@salesforce/label/c.Status';
import reasonRequestedLabel from '@salesforce/label/c.Reason_requested';
import reasonRejectionLabel from '@salesforce/label/c.Reason_rejection';
import submittedOnLabel from '@salesforce/label/c.Submitted_on';
import approvedOnLabel from '@salesforce/label/c.Approved_on';
import submittedLabel from '@salesforce/label/c.Submitted';
import approvedLabel from '@salesforce/label/c.Approved';
import openActionsLabel from '@salesforce/label/c.Open_actions';
import actionsLabel from '@salesforce/label/c.Actions';
import filesLabel from '@salesforce/label/c.Files';
import recallWarningLabel from '@salesforce/label/c.Some_items_cannot_be_recalled_because_they_were_submitted_by_Hero';
import requirementsLabel from '@salesforce/label/c.Requirements';
import shareWithCustomerWarningLabel from '@salesforce/label/c.Please_mind_that_this_item_is_shared_with_the_customer';
import noDossierItemsFoundLabel from '@salesforce/label/c.No_dossier_items_found';
import sharedWithCustomerLabel from '@salesforce/label/c.Shared_with_customer';
import yesLabel from '@salesforce/label/c.Yes';
import expandAllLabel from '@salesforce/label/c.Expand_all';
import collapseAllLabel from '@salesforce/label/c.Collapse_all';
import notInterestedLabel from '@salesforce/label/c.Not_interested';
import downloadLabel from '@salesforce/label/c.Download';

const labels = {
	dossierComponent: dossierComponentLabel,
	name: nameLabel,
	submit: submit,
	recall: recall,
	submitAll: submitAll,
	status: StatusLabel,
	reasonRequested: reasonRequestedLabel,
	reasonRejection: reasonRejectionLabel,
	submittedOn: submittedOnLabel,
	approvedOn: approvedOnLabel,
	submitted: submittedLabel,
	approved: approvedLabel,
	openActions: openActionsLabel,
	actions: actionsLabel,
	files: filesLabel,
	download: downloadLabel,
	recallWarning: recallWarningLabel,
	requirements: requirementsLabel,
	shareWithCustomerWarning: shareWithCustomerWarningLabel,
	noDossierItemsFound: noDossierItemsFoundLabel,
	sharedWithCustomer: sharedWithCustomerLabel,
	yes: yesLabel,
	expandAll: expandAllLabel,
	collapseAll: collapseAllLabel,
	notInterested: notInterestedLabel
}

export default class Helper {
    labels = labels;

    getLabels() {
        return this.labels;
    }
}