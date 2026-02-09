CREATE PROCEDURE [Usp_Get_TimesheetForGeneratePDF] 
-- --=============================================
--	--Author		: Shailesh Desai
--	--Create date	: 05-MARCH-2021
--	--Description	: Get Timesheet Information for Generate PDF File...
--	--Parameters	: Exec Usp_Get_TimesheetForGeneratePDF 1
-- --=============================================
--DECLARE

@QBTimesheetID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

			 DECLARE @EmploymentMasterID INT = 0;

			 SET @EmploymentMasterID = (SELECT EmploymentMasterID FROM QBTimesheet WHERE QBTimesheetID = @QBTimesheetID)

             SELECT QBTimesheetID,
                    TS.EmploymentMasterID,
					EM.EmployeeName,
					FCM.ClientName,
                    TS.ClientID,
					CONVERT(VARCHAR(6), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = @QBTimesheetID AND IsDeleted = 0), 107) + SPACE(1) + '-' + SPACE(1) + 
					CONVERT(VARCHAR(6), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = @QBTimesheetID AND IsDeleted = 0), 107) AS WeekDates,
					CONVERT(VARCHAR(12), (Select Min(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = @QBTimesheetID AND IsDeleted = 0), 101) + SPACE(1) + '-' + SPACE(1) + 
					CONVERT(VARCHAR(12), (Select Max(QBTDated) from QBTimesheetWorkedHours QH WITH(NOLOCK) WHERE QH.QBTimesheetID = @QBTimesheetID AND IsDeleted = 0), 101) AS DateRange,
                    QBTWeekNo,
                    QBTYear AS [Year],
					ApprovedDate = (SELECT CONVERT(VARCHAR, ApprovedDate, 100) FROM QBTimesheetApprovedTxn WITH (NOLOCK) WHERE QBTimesheetID = @QBTimesheetID),
					ApprovedTimesheetDate = (SELECT CONVERT(VARCHAR, ApprovedDate, 101) FROM QBTimesheetApprovedTxn WITH (NOLOCK) WHERE QBTimesheetID = @QBTimesheetID),
					ApprovedName = (SELECT UM.DisplayUserName FROM QBTimesheetApprovedTxn QBTA WITH (NOLOCK)
					Inner Join UserMaster UM WITH(NOLOCK) ON UM.UserID = QBTA.ApprovedBy WHERE QBTimesheetID = @QBTimesheetID),
					PendingDate = (SELECT TOP 1 CONVERT(VARCHAR, CreatedDate, 100) FROM QBTimesheetPendingTxn WHERE QBTimesheetID = @QBTimesheetID ORDER BY CreatedDate DESC),
					PendingTimesheetDate = (SELECT TOP 1 CONVERT(VARCHAR, CreatedDate, 101) FROM QBTimesheetPendingTxn WHERE QBTimesheetID = @QBTimesheetID ORDER BY CreatedDate DESC),
                    TimesheetStatus = CASE
                                          WHEN EXISTS
									    (
										   SELECT 1
										   FROM QBTimesheetWorkedHours QBTWH WITH (NOLOCK)
										   WHERE QBTWH.QBTimesheetID = @QBTimesheetID
											    AND EXISTS
										   (
											  SELECT 1
											  FROM InvoiceDetail I WITH (NOLOCK)
											  WHERE CHARINDEX(CONVERT( VARCHAR, QBTWH.QBTimesheetWorkedHoursID), I.QBTimesheetWorkedHoursID) > 0
										   )
									    )
                                          THEN 'Invoice'
                                          WHEN
									    (
										   SELECT 1
										   FROM QBTimesheetApprovedTxn  WITH (NOLOCK)
										   WHERE QBTimesheetID = @QBTimesheetID
									    ) > 0
                                          THEN 'Approved'
                                          ELSE 'Pending'
                                      END
						,CostCenterNumber = CCN.CostCenterNumber
						,EmployeeSID = CCN.EmployeeSID
						,Supplier = CCN.CompanyName
             FROM [dbo].[QBTimesheet] TS WITH (NOLOCK)
			 Inner Join EmploymentMaster EM WITH(NOLOCK) ON EM.EmploymentMasterID = TS.EmploymentMasterID
			 INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = TS.ClientID			 
			 INNER JOIN CandidateEffectiveBillRate CBR WITH(NOLOCK) ON CBR.EmploymentMasterID = EM.EmploymentMasterID
				 LEFT JOIN (SELECT RM.CostCenterNumber
								,EOTxn.EmploymentOATXNID								
								,CM.EmployeeSID
								,CNM.CompanyName
							 FROM Selection S WITH (NOLOCK)
								  INNER JOIN SingleSelection SS WITH (NOLOCK) ON S.SelectionID = SS.SelectionID
								  INNER JOIN RequirementMaster RM WITH (NOLOCK) ON S.RequirementID = RM.RequirementID								  
								  INNER JOIN MultipleSelection MS WITH (NOLOCK) ON MS.SelectionID = S.SelectionID
								  INNER JOIN OfferAcceptedTXN OAT WITH (NOLOCK) ON OAT.MultipleSelectionID = MS.MultipleSelectionID
								  INNER JOIN OfferAcceptedMaster OAM WITH (NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
								  LEFT OUTER JOIN EmploymentOfferAcceptedTXN EOTxn WITH (NOLOCK) ON EOTxn.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
								  LEFT JOIN EmploymentMaster EM WITH (NOLOCK) ON EOTxn.EmploymentMasterID = EM.EmploymentMasterID
								  Left Join Employment E  WITH (NOLOCK) ON E.EmploymentOATXNID = EOTxn.EmploymentOATXNID
								  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = EM.CandidateID
								  Inner Join CompanyMaster CNM WITH (NOLOCK) ON CNM.CompanyID = CM.CompanyID								  
							 ) AS CCN ON CCN.EmploymentOATXNID = CBR.EmploymentOATXNID	
             WHERE QBTimesheetID = @QBTimesheetID;

             --DECLARE @QBTDated AS VARCHAR(MAX);
             --SELECT @QBTDated = COALESCE(@QBTDated+', ', '')+QUOTENAME(CAST(DateNM AS VARCHAR(20)))
             --FROM
             --(
             --    SELECT DISTINCT
             --           QBTDated,
             --           CONVERT( VARCHAR(3), DATENAME(dw, CAST(QBTDated AS DATE)))+'Hours' DateNM,
             --           TS.QBTimesheetID
             --    FROM dbo.QBTimesheetWorkedHours TSWH WITH (NOLOCK)
             --         INNER JOIN [dbo].[QBTimesheet] TS ON TS.QBTimesheetID = TSWH.QBTimesheetID
             --    WHERE TS.QBTimesheetID = @QBTimesheetID
             --) QBTimesheetWorkedHours
             --ORDER BY QBTimesheetID,
             --         CAST(QBTDated AS DATE);
	


			SELECT TSWH.QBTimesheetID
					,EmploymentMasterID
					,QBT.QBTPayRollTypeID
					,QBT.QBTPayRollTypeText
					,TSWH.QBTNotes					
					,CAST(QBTDated as Date) AS QBTDated
					,TSWH.QBTHoursWorked					
					,TS.QBTWeekNo
					,'Test' AS Project
					,TotalHrs = (SELECT SUM(QBTHoursWorked) FROM QBTimesheetWorkedHours WHERE QBTimesheetID = @QBTimesheetID AND IsDeleted = 0)
					,AllTotalHrs = (SELECT SUM(QBTHoursWorked) FROM QBTimesheetWorkedHours WHERE QBTimesheetID = @QBTimesheetID AND IsDeleted = 0)					
			FROM QBTimesheetWorkedHours  TSWH WITH(NOLOCK)
					INNER JOIN QBTimesheet TS WITH(NOLOCK)  ON  TS.QBTimesheetID  = TSWH.QBTimesheetID
					INNER JOIN QBTPayRollTypeMaster QBT WITH(NOLOCK)  ON  QBT.QBTPayRollTypeID  = TSWH.QBTPayRollTypeID
			WHERE TSWH.QBTimesheetID = @QBTimesheetID  AND IsDeleted = 0	
			Order by TSWH.QBTDated ASC		

	Select
		RM.ClientJobCode
		,CMM.CategoryName
		,'' AS AssignmentProject 
		--,CONVERT(VARCHAR,RM.RequirementOpenDate ,101) +' - '+ CONVERT(VARCHAR,RM.RequirementCloseTentativeDate ,101) AS DateRange
		,RM.CostCenterNumber AS CostCenter
		,JTM.JobTitleText
		,DM.DepartmentName        
		,CASE WHEN E.ShiftPreference = 1 THEN '1st Shift' 
						WHEN E.ShiftPreference = 2 THEN '2nd Shift' 
						WHEN E.ShiftPreference = 3 THEN '3rd Shift' 
						ELSE '1st Shift' END AS Descrition
		--,'1st Shift' AS Descrition
		,HiringManager = (SELECT TOP 1 CHM.ClientHiringManagerName FROM RequirementHiringManagerTxn RHT WITH(NOLOCK)
							INNER JOIN ClientHiringManagerMaster CHM WITH(NOLOCK) ON CHM.ClientHiringManagerID = RHT.ClientHiringManagerID
							WHERE RHT.RequirementID = RM.RequirementID)
		,BillingLocation = (SELECT AM.Address1 FROM RequirementLocation RL WITH(NOLOCK)
							INNER JOIN AddressMaster AM WITH(NOLOCK) ON AM.AddressID = RL.AddressID
							WHERE RL.RequirementID = RM.RequirementID)
		from EmploymentMaster EM WITH(NOLOCK)
		Inner Join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK) ON EOTxn.EmploymentMasterID = EM.EmploymentMasterID
		Left Join Employment E  WITH (NOLOCK) ON E.EmploymentOATXNID = EOTxn.EmploymentOATXNID
		Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOTxn.OfferAcceptedTXNID
		Inner join OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID=OAT.OfferAcceptedID
		Inner Join MultipleSelection MS WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
		Inner Join Selection S WITH(NOLOCK) ON S.SelectionID = MS.SelectionID
		Inner Join SingleSelection SS WITH(NOLOCK) ON SS.SelectionID = S.SelectionID
		Inner Join RequirementMaster RM WITH(NOLOCK) ON RM.RequirementID = S.RequirementID
		Inner Join DepartmentMaster DM  WITH (NOLOCK) ON DM.DepartmentID = RM.DepartmentID			
		LEFT JOIN CategoryMaster CMM WITH(NOLOCK) ON CMM.CategoryID = RM.CategoryID		
		LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = RM.JobTitleID
		LEFT OUTER JOIN (SELECT EmploymentOATXNID , EmploymentExpectedEndDate AS EEDate
							 FROM EmploymentEnd ED WITH(NOLOCK) 
								where ModifiedDate = (Select Max(ED1.ModifiedDate) FROM EmploymentEnd ED1 WITH(NOLOCK)
															Where ED.EmploymentOATXNID = ED1.EmploymentOATXNID GROUP BY ED1.EmploymentOATXNID)
						) enddate ON enddate.EmploymentOATXNID = EOTxn.EmploymentOATXNID
	Where EM.EmploymentMasterID = @EmploymentMasterID
		AND MS.ActionTaken = 7
		AND SS.ActionID = 7

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

