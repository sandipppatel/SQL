


CREATE VIEW [dbo].[vw_EmployeeQBWorkHours]
AS

SELECT ClientName, EmployeeName,EmployeeId, EmployeeNameMst, QBTWeekNo, QBTYear, QBTDated, [Salary],[Sick Salary],[Vacation Salary],[Adjustment from last payroll],[Adjustment of OT],[Adjustment of OT of Raise],[Adjustment of Raise],[Double Time Pay],[Hourly Rate],[Overtime Hourly Rate],[Sick Hourly Rate],[Travel Rate],[Vacation Hourly Rate]
 FROM 
(

--For All Entry With 0
	SELECT  EM.EmploymentMasterID,REPLACE(IsNULL(CM.FirstName,''),' ','') +' '+ rtrim(isnull(cm.LastName,'')) as EmployeeName ,
	EM.EmployeeId,
	EM.EmployeeName AS EmployeeNameMst,
	ISNULL(QBT.QBTWeekNo,0) as QBTWeekNo,
	 ISNULL(QBT.QBTYear,0) as QBTYear, 
	 ISNULL(QBTW.QBTHoursWorked,0) as QBTHoursWorked,
	 ISNULL(QBTP.QBTPayRollTypeText,NULL) as QBTPayRollTypeText,
	 CLM.ClientName
	 ,QBTW.QBTDated
	FROM OfferAcceptedMaster OAM WITH(NOLOCK)
	Inner join	OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
	Inner join	EmploymentOfferAcceptedTXN EOAT WITH(NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
	LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID = EOAT.EmploymentOATXNID
	inner join EmploymentMaster EM WITH(NOLOCK) ON 	EOAT.EmploymentMasterID = EM.EmploymentMasterID
	inner join CandidateMaster CM WITH(NOLOCK) ON 	CM.CandidateID=EM.CandidateID
	Left join QBTimesheet QBT WITH(NOLOCK) ON QBT.EmploymentMasterID = EM.EmploymentMasterID
	Left join dbo.QBTimesheetWorkedHours QBTW  WITH(NOLOCK) ON QBTW.QBTimesheetID = QBT.QBTimesheetID 
	Left join dbo.QBTPayRollTypeMaster QBTP  WITH(NOLOCK) ON QBTP.QBTPayRollTypeID = QBTW.QBTPayRollTypeID
	--inner join OfferAcceptedTXN OAT  WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
	inner join MultipleSelection MS  WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
	inner join SingleSelection SS  WITH(NOLOCK) ON ss.SelectionID = MS.SelectionID
	inner join Selection S  WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
	inner join RequirementMaster RM WITH(NOLOCK)  ON RM.RequirementID = S.RequirementID
	inner join ClientMaster CLM  WITH(NOLOCK) ON CLM.ClientID = RM.ClientID
	WHERE --EOAT.IsEmployee = 1 AND (OAM.OfferAcceptedEndDate >= GETDATE() OR OAM.OfferAcceptedEndDate is null) AND
			 --HiringStatusID = 2 
			 SS.ActionID=7	
			 and MS.ActionTaken=7  
			 and  HiringStatusID = 2  
			 and EmploymentProjectStatusMasterID  IN (1,10,11)
			 AND CLM.ClientAccountTypeID = 1
			 AND CLM.ClientID <> 110
			 AND QBTW.IsDeleted = 0
)AS SS
pivot
(
	SUM(QBTHoursWorked) FOR  QBTPayRollTypeText IN ([Salary],[Sick Salary],[Vacation Salary],[Adjustment from last payroll],[Adjustment of OT],[Adjustment of OT of Raise],[Adjustment of Raise],[Double Time Pay],[Hourly Rate],[Overtime Hourly Rate],[Sick Hourly Rate],[Travel Rate],[Vacation Hourly Rate])
)AS SS

GO

