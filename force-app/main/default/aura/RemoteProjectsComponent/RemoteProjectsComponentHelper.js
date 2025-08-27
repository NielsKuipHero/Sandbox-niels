({
  getData: function (cmp) {
    //Roep controller apexcallout aan.
    var action = cmp.get("c.GetList");

    //Haal email op
    var currentemail = cmp.get("v.email");

    var email = null;
    if (currentemail == "") {
      email = $A.get("$SObjectType.CurrentUser.Email");
    } else {
      email = currentemail;
    }

    //defineer variable om mee te geven aan action
    action.setParams({ emailaddresses: email });

    action.setCallback(
      this,
      $A.getCallback(function (response) {
        var state = response.getState();
        if (state === "SUCCESS") {
          // loop through variables to trim results of date fields
          cmp.set("v.mydata", response.getReturnValue());
          //console.log(response.getReturnValue());
          //verbergen van de spinner.
          cmp.set("v.isLoading", false);
        } else if (state === "ERROR") {
          var errors = response.getError();
          //todo: geef errortext
          console.error(errors);
        }
      })
    );

    $A.enqueueAction(action);
  },
  getRowActions: function (cmp, row, doneCallback) {
    var actions = [
      //{
      //     'label': 'Toon details',
      //     'iconName': 'utility:description',
      //     'name': 'show_details'
      // }
    ];
    var contractProlongation = {
      label: "Verleng contract",
      iconName: "utility:success",
      name: "prolongation",
    };
    var contractStop = {
      label: "Beëindig contract",
      iconName: "utility:error",
      name: "stop_contract",
    };
    // var contractUpdate = {
    //   label: "Wijzig contract",
    //   iconName: "utility:approval",
    //   name: "publish",
    // };

    if (row.salesPhase > 1 || row.dateEnd != null) {
      // actions.push({
      //     'label': 'Unpublish',
      //     'iconName': 'utility:edit',
      //     'name': 'unpublish'
      // });
      contractProlongation.disabled = "true";
      contractStop.disabled = "true";
      // contractUpdate.disabled = "true";
    } else {
      // actions.push({
      //     'label': 'Wijzig contract',
      //     'iconName': 'utility:approval',
      //     'name': 'publish'
      // });
    }

    actions.push(contractProlongation);
    actions.push(contractStop);
    // actions.push(contractUpdate);

    // simulate a trip to the server
    setTimeout(
      $A.getCallback(function () {
        doneCallback(actions);
      }),
      200
    );
  },
  callProlognationModal: function (cmp, row, typeOfUpdate) {
    var modalBody;
    let lines = [];
    if (row != null) {
      lines.push(row);
    } else {
      lines = cmp.find("projectsTable").getSelectedRows();
    }
    $A.createComponent(
      "c:RemoteProjectsProlongationComponent",
      { arrProjects: lines, strTypeOfUpdate: typeOfUpdate },
      function (content, status) {
        if (status === "SUCCESS") {
          var headerTitle =
            typeOfUpdate == "Prolongation"
              ? cmp.get("v.strButtnProlongation")
              : cmp.get("v.strButtnTermiation");
          modalBody = content;
          cmp.find("overlayLib").showCustomModal({
            header: headerTitle,
            body: content,
            showCloseButton: false,
            cssClass: "mymodal",
            closeCallback: function () {
              console.log("test");
              $A.get("e.force:refreshView").fire();
              this.getData(cmp);
              console.log("test2");
            },
          });
        }
      }
    );
  },
});