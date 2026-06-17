const cds = require('@sap/cds')

module.exports = cds.service.impl(async function (srv) {

  const { LeaveRequests } = srv.entities

  // Auto-calculate days and set status on CREATE
  srv.before('CREATE', LeaveRequests, async (req) => {
    const { startDate, endDate } = req.data
    if (startDate && endDate) {
      const start = new Date(startDate)
      const end   = new Date(endDate)
      if (end < start) return req.error(400, 'End date must be after start date')
      const diff = (end - start) / (1000 * 60 * 60 * 24)
      req.data.days = Math.ceil(diff) + 1
    }
    req.data.status = 'Open'
  })

  // Set criticality based on status after every READ
  srv.after('READ', LeaveRequests, (results) => {
    const list = Array.isArray(results) ? results : [results]
    list.forEach(req => {
      if (req.status === 'Approved')      req.criticality = 3
      else if (req.status === 'Rejected') req.criticality = 1
      else                                req.criticality = 2
    })
  })

  // Approve action
  srv.on('approve', LeaveRequests, async (req) => {
    const { ID } = req.params[0]
    const { managerNote } = req.data
    await UPDATE(LeaveRequests)
      .set({ status: 'Approved', managerNote })
      .where({ ID })
    return { message: 'Leave approved successfully' }
  })

  // Reject action
  srv.on('rejectLeave', LeaveRequests, async (req) => {
    const { ID } = req.params[0]
    const { managerNote } = req.data
    await UPDATE(LeaveRequests)
      .set({ status: 'Rejected', managerNote })
      .where({ ID })
    return { message: 'Leave rejected' }
  })

})