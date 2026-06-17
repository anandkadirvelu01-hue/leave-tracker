using { syzlon.leave as db } from '../db/schema';

service LeaveService @(path: '/leave') {

  entity LeaveRequests as projection on db.LeaveRequests
    actions {
      action approve(managerNote : String);
      action rejectLeave(managerNote : String);
    };
}

annotate LeaveService.LeaveRequests with @(

  UI.LineItem: [
    { Value: employeeId,   Label: 'Employee ID'   },
    { Value: employeeName, Label: 'Employee Name' },
    { Value: leaveType,    Label: 'Leave Type'    },
    { Value: startDate,    Label: 'Start Date'    },
    { Value: endDate,      Label: 'End Date'      },
    { Value: days,         Label: 'Days'          },
    {
      $Type                    : 'UI.DataField',
      Value                    : status,
      Label                    : 'Status',
      Criticality              : criticality,
      CriticalityRepresentation: #WithIcon,
      ![@UI.Importance]        : #High
    }
  ],

  UI.FieldGroup #Details: {
    Label: 'Leave Details',
    Data: [
      { Value: employeeId   },
      { Value: employeeName },
      { Value: leaveType    },
      { Value: startDate    },
      { Value: endDate      },
      { Value: days         },
      { Value: reason       },
      { Value: status       },
      { Value: managerNote  }
    ]
  },

  UI.Facets: [
    {
      $Type : 'UI.ReferenceFacet',
      Label : 'Leave Details',
      Target: '@UI.FieldGroup#Details'
    }
  ],

  UI.HeaderInfo: {
    TypeName      : 'Leave Request',
    TypeNamePlural: 'Leave Requests',
    Title         : { Value: employeeName },
    Description   : { Value: leaveType   }
  }
);

annotate LeaveService.LeaveRequests with {
  status @(
    UI.ValueCriticalityMapping: [
      { Value: 'Approved', Criticality: #Positive },
      { Value: 'Rejected', Criticality: #Negative },
      { Value: 'Open',     Criticality: #Neutral  }
    ]
  );
  criticality @UI.Hidden;
}