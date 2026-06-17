namespace syzlon.leave;
using { managed } from '@sap/cds/common';

entity LeaveRequests : managed {
  key ID              : UUID;
  employeeId          : String(50)  not null;
  employeeName        : String(100) not null;
  leaveType           : String(20)  not null;
  startDate           : Date        not null;
  endDate             : Date        not null;
  days                : Integer;
  reason              : String(500);
  status              : String(20)  default 'Open';
  managerNote         : String(500);
  virtual criticality : Integer;
}