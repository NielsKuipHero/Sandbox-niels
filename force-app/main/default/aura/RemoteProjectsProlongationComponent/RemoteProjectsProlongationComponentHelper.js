({
  updateProjects: function (component) {
    var result = component.get("v.arrProjects");
    for (var i in result) {
      //set up[dat module to readonly of there is already a flow going on]
      result[i].setReadOnly =
        result[i].salesPhase > 1 || result[i].dateEnd != null ? true : false;
      result[i].SetReadOnlyText =
        result[i].salesPhase > 1
          ? "Er staat een actie open op dit project, hierdoor is het niet mogelijk deze te updaten."
          : null;
      result[i].SetReadOnlyText =
        result[i].dateEnd != null
          ? "Dit project heeft een defintieve einddatum, hierdoor is het niet meer mogelijk om een aanpassing te maken op dit project"
          : null;

      //console.log(result[i]);
      //huidige datumstring naar date
      var nbd = new Date(result[0].dateBusiness);
      var type = component.get("v.strTypeOfUpdate");
      if (type == "Prolongation") {
        //voeg 3 maanden aan contract toe
        nbd.setMonth(nbd.getMonth() + 3);
        //en set als nieuwe business date
        result[i].dateBusinessNew = nbd.toISOString();
      } else {
        //set current dty in format yyyy-mm-dd for min input format
        var dd = nbd.getDate();
        var mm = nbd.getMonth() + 1; //January is 0!
        var yyyy = nbd.getFullYear();
        // if date is less then 10, then append 0 before date
        if (dd < 10) {
          dd = "0" + dd;
        }
        // if month is less then 10, then append 0 before date
        if (mm < 10) {
          mm = "0" + mm;
        }
        result[i].dateBusinessNew = yyyy + "-" + mm + "-" + dd;
      }
    }
    //schrijf component terug naar hoofd;
    component.set("v.arrProjects", result);
  },
  setNewBusinessDate: function (date) {
    //huidige datumstring naar date
    var newbusinessdate = new Date(date);
    //voeg 3 maanden aan contract toe
    newbusinessdate.setMonth(newbusinessdate.getMonth() + 3);
    return newbusinessdate;
  },
  setOkButtenLabel: function (component) {
    var type = component.get("v.strTypeOfUpdate");
    if (type == "Prolongation") {
      component.set("v.strOkButtonLabel", "Verleng");
    } else {
      component.set("v.strOkButtonLabel", "Beëindig");
    }
  },
  setMinimumTerminationDate: function (component) {
    var today = new Date();
    var dd = today.getDate();
    var mm = today.getMonth() + 2; //January is 0!
    var yyyy = today.getFullYear();
    // if date is less then 10, then append 0 before date
    if (dd < 10) {
      dd = "0" + dd;
    }
    // if month is less then 10, then append 0 before date
    if (mm < 10) {
      mm = "0" + mm;
    }
    var nextMonthFormattedDate = yyyy + "-" + mm + "-" + dd;
    component.set("v.strMinumTerminationDate", nextMonthFormattedDate);
  },
  updateContractProlongation: function (cmp) {
    this.updateContract(cmp, "c.SetBusinessDate");
  },
  updateContractStop: function (cmp) {
    this.updateContract(cmp, "c.SetEndDate");
  },
  //Function for handling contractchanges
  updateContract: function (cmp, controllername) {
    var projectsToUpdate = cmp.get("v.arrProjects");
    //Loop through items to remove read only object items.
    projectsToUpdate.forEach(function (project) {
      console.log(project);
      if (project.setReadOnly == true) {
        var index = projectsToUpdate.indexOf(project);

        if (index > -1) {
          projectsToUpdate.splice(index, 1);
        }
      }
    });
    // console.log(projectsToUpdate);
    var action = cmp.get(controllername);
    action.setParams({ projects: projectsToUpdate });

    action.setCallback(
      this,
      $A.getCallback(function (response) {
        //alert(JSON.stringify(response.getReturnValue()));
        cmp.set("v.arrUpdateRecordStatus", response.getReturnValue());

        var state = response.getState();
        if (state === "SUCCESS") {
        } else if (state === "ERROR") {
          var errors = response.getError();
          //todo: geef errortext

          console.error(errors);
        }
        if (JSON.stringify(response.getReturnValue()) == null) {
        } else {
          var returnvar = cmp.get("v.arrUpdateRecordStatus");
          var arrStatusmessage = returnvar.map(function (response) {
            return response["response"] + "\n";
          });
          //Set variant
          var variant = "";
          var arrStatuscode = returnvar.map(function (response) {
            return response["statusCode"];
          });
          console.log(arrStatuscode);
          if (arrStatuscode.includes(200) && arrStatuscode.includes(400)) {
            variant = "warning";
          } else if (arrStatuscode.includes(200)) {
            variant = "success";
          } else {
            variant = "error";
          }

          console.log(arrStatusmessage.join());
          cmp.find("notifLib").showToast({
            variant: variant,
            // title: "Notif library Success!",
            mode: "dismisable", //dismisable
            message: arrStatusmessage.join(""),
          });
          cmp.find("overlayLib").notifyClose();
        }
      })
    );
    $A.enqueueAction(action);
  },
});