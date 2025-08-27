({
    init: function (cmp, event, helper) {
        helper.updateProjects(cmp);
        helper.setOkButtenLabel(cmp);
        helper.setMinimumTerminationDate(cmp);

    },
    handleCancel: function (cmp, event, helper) {
        //closes the modal or popover from the component
        cmp.find("overlayLib").notifyClose();

    },
    handleOK: function (cmp, event, helper) {
        //do something
        var strTypeOfupdate = cmp.get('v.strTypeOfUpdate');
        if (strTypeOfupdate == 'Prolongation') {
            helper.updateContractProlongation(cmp);
        } else {
            helper.updateContractStop(cmp);
        }
    },
})