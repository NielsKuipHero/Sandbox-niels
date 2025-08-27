({
    init: function (cmp, event, helper) {
        var rowActions = helper.getRowActions.bind(this, cmp);

        cmp.set('v.mycolumns', [
            { label: 'Medewerker', fieldName: 'description', type: 'text' },
            { label: 'Functieomschrivijng', fieldName: 'functionDescription', type: 'text' },
            { label: 'Inhuurtarief', fieldName: 'SalesRate', type: 'currency', typeAttributes: { currencyCode: 'EUR' } },
            { label: 'Startdatum', fieldName: 'dateBegin', type: 'date', typeAttributes: { day: 'numeric', month: 'short', year: 'numeric' } },
            { label: '(Verwachte) Einddatum', fieldName: 'dateBusiness', type: 'date', typeAttributes: { day: 'numeric', month: 'short', year: 'numeric' } },
            { label: 'Werkelijke  Einddatum', fieldName: 'dateEnd', type: 'date', typeAttributes: { day: 'numeric', month: 'short', year: 'numeric' } },
            { type: 'action', typeAttributes: { rowActions: rowActions } }

        ]);
        helper.getData(cmp);
    },
    handleClick: function (cmp, event, helper) {
        // alert("You clicked: " + event.getSource().get("v.label"));
        let lines = [];
        lines = cmp.find('projectsTable').getSelectedRows();
        console.log(JSON.stringify(lines));
    },
    handleRowAction: function (cmp, event, helper) {
        var action = event.getParam('action');
        var row = event.getParam('row');

        switch (action.name) {
            case 'show_details':
                alert('Showing Details: ' + JSON.stringify(row));
                break;
            case 'prolongation':
                // alert(row);
                helper.callProlognationModal(cmp, row, 'Prolongation');
                break;
            case 'stop_contract':
                helper.callProlognationModal(cmp, row, 'Terminiation');
                break;
            case 'unpublish':
                helper.unpublishBook(cmp, row);
                break;
            case 'delete':
                helper.removeBook(cmp, row);
                break;
        }
    },

    handleProjectProlongation: function (cmp, evt, helper) {
        helper.callProlognationModal(cmp, null, 'Prolongation');
    },
    handleProjectTermination: function (cmp, evt, helper) {
        helper.callProlognationModal(cmp, null, 'Terminiation');
    },
    updateProlongationButtonAndText: function (cmp, event) {
        //get selected rows
        var selectedRows = event.getParam('selectedRows');
        // console.log(selectedRows);
        if (selectedRows.length == 0) {
            //indien regels  niet geselecteerd zijn dan disable button
            cmp.set('v.boolDisableActionBtn', true);
        }
        else {
            //indien regels   geselecteerd zijn dan enable button
            cmp.set('v.boolDisableActionBtn', false);
            if (selectedRows.length > 1) {
                cmp.set('v.strButtnProlongation', 'Verleng contracten');
                cmp.set('v.strButtnTermiation', 'Beëindig contracten');

            }
            else {
                cmp.set('v.strButtnProlongation', 'Verleng contract')
                cmp.set('v.strButtnTermiation', 'Beëindig contract');


            }
        };
        //cmp.set('v.selectedRowsCount', selectedRows.length);
    }

})