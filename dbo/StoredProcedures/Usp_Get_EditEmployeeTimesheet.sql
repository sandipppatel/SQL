
CREATE PROCEDURE [dbo].[Usp_Get_EditEmployeeTimesheet] 
-- --=============================================
--	--Author		: Shailesh Desai
--	--Create date	: 22-06-2020
--	--Description	: Get Edit Employee Timesheet Information timesheet wise...
--	--Parameters	: Exec Usp_Get_EditEmployeeTimesheet 2
-- --=============================================
--DECLARE

@QBTimesheetID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;

             --IF @Year = 0 
             --BEGIN
             --	SET @Year = Year(GETDATE()) 
             --END 

             SELECT QBTimesheetID,
                    TS.EmploymentMasterID,
                    --,QBTNotes
                    --,QBTIsBillable
                    TS.ClientID,
                    QBTWeekNo,
                    QBTYear AS [Year],
                    CM.ClientName,
                    EM.EmployeeName,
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
                 FROM QBTimesheetApprovedTxn WITH (NOLOCK)
                 WHERE QBTimesheetID = @QBTimesheetID
             ) > 0
                                          THEN 'Approved'
                                          WHEN EXISTS
             (
                 SELECT 1
                 FROM QBTimesheetRejectTxn WITH (NOLOCK)
                 WHERE QBTimesheetID = @QBTimesheetID
                       AND IsReject = 1
             )
                                          THEN 'Rejected'
                                          WHEN EXISTS
             (
                 SELECT 1
                 FROM QBTimesheet WITH (NOLOCK)
                 WHERE QBTimesheetID = @QBTimesheetID
                       AND IsSubmit = 1
             )
                                          THEN 'Pending Approval'
                                          ELSE 'Not Submitted'
                                      END,
                    TimeSheetComment = CASE
                                           WHEN
             (
                 SELECT 1
                 FROM QBTimesheetApprovedTxn WITH (NOLOCK)
                 WHERE QBTimesheetID = @QBTimesheetID
             ) > 0
                                           THEN
             (
                 SELECT TOP 1 [Description]
                 FROM QBTimesheetApprovedTxn WITH (NOLOCK)
                 WHERE QBTimesheetID = @QBTimesheetID
                 ORDER BY QBTimesheetApprovedTxnID DESC
             )
                                           WHEN EXISTS
             (
                 SELECT 1
                 FROM QBTimesheetRejectTxn WITH (NOLOCK)
                 WHERE QBTimesheetID = @QBTimesheetID
                       AND IsReject = 1
             )
                                           THEN
             (
                 SELECT TOP 1 [Description]
                 FROM QBTimesheetRejectTxn WITH (NOLOCK)
                 WHERE QBTimesheetID = @QBTimesheetID
                 ORDER BY QBTimesheetRejectTxnID DESC
             )
                                           ELSE NULL
                                       END						,
                    --   ,CostCenterNumber = NULL,
                    --EmployeeSID = (SELECT ISNULL(CM.EmployeeSID,'') FROM EmploymentMaster EM1 WITH(NOLOCK) 
                    --					INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID = EM1.CandidateID
                    --					WHERE EM1.EmploymentMasterID = EM.EmploymentMasterID)
                    --,CostCenterNumber = NULL,
                    --EmployeeSID = NULL
                    CostCenterNumber = CCN.CostCenterNumber
					,EmployeeSID = CCN.EmployeeSID             
             FROM [dbo].[QBTimesheet] TS WITH (NOLOCK)
                  INNER JOIN FinanceClientMaster CM WITH (NOLOCK) ON CM.FinanceClientID = TS.ClientID
                  INNER JOIN EmploymentMaster EM WITH (NOLOCK) ON EM.EmploymentMasterID = TS.EmploymentMasterID
				  INNER JOIN CandidateEffectiveBillRate CBR WITH(NOLOCK) ON CBR.EmploymentMasterID = EM.EmploymentMasterID
				  LEFT JOIN (SELECT RM.CostCenterNumber
								,EOTxn.EmploymentOATXNID								
								,CM.EmployeeSID								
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
							 ) AS CCN ON CCN.EmploymentOATXNID = CBR.EmploymentOATXNID	
             WHERE QBTimesheetID = @QBTimesheetID;


             DECLARE @QBTDated AS VARCHAR(MAX);
             SELECT @QBTDated = COALESCE(@QBTDated+', ', '')+QUOTENAME(CAST(DateNM AS VARCHAR(20)))
             FROM
             (
                 SELECT DISTINCT
                        QBTDated,
                        CONVERT( VARCHAR(3), DATENAME(dw, CAST(QBTDated AS DATE)))+'Hours' DateNM,
                        TS.QBTimesheetID
                 FROM dbo.QBTimesheetWorkedHours TSWH WITH (NOLOCK)
                      INNER JOIN [dbo].[QBTimesheet] TS ON TS.QBTimesheetID = TSWH.QBTimesheetID
                 WHERE TS.QBTimesheetID = @QBTimesheetID
             ) QBTimesheetWorkedHours
             ORDER BY QBTimesheetID,
                      CAST(QBTDated AS DATE);
             DECLARE @DynamicPIVOT AS VARCHAR(MAX)= '';

             ----SELECT @DynamicPIVOT = 'SELECT QBTimesheetID,EmploymentMasterID,QBTPayRollTypeID,QBTNotes,QBTIsBillable, ClientID,  ' + @QBTDated + 
             SELECT @DynamicPIVOT = 'SELECT QBTimesheetID,ClientID,QBTPayRollTypeID,QBTNotes,QBTIsBillable,'+@QBTDated+', (TotalHrs) TotalHrs FROM (
				SELECT TOP 1000000  TS.QBTimesheetID,EmploymentMasterID,QBTPayRollTypeID, TSWH.QBTNotes, TSWH.QBTIsBillable,TSWH.IsDeleted,TS.ClientID, Convert(Varchar(3), Datename(dw,CAST(QBTDated as DAte))) + ''Hours'' QBTDated, TSWH.QBTHoursWorked, TS.QBTWeekNo,
				 TotalHrs =   (Select sum((TSWH1.QBTHoursWorked))
							 FROM dbo.QBTimesheetWorkedHours  TSWH1 WITH(NOLOCK) 
							 Where TSWH1.QBTimesheetID = TSWH.QBTimesheetID and TSWH1.QBTPayRollTypeID = TSWH.QBTPayRollTypeID
							 AND TS.QBTimesheetID =  '+RTRIM(LTRIM(STR(@QBTimesheetID)))+' and IsDeleted = '+'0'+'
							 Group by TSWH1.QBTimesheetID,TSWH1.QBTPayRollTypeID) , 
				QBTimesheetWorkedHoursID = (Select Max(TSWH1.QBTimesheetWorkedHoursID)
							 FROM dbo.QBTimesheetWorkedHours  TSWH1 WITH(NOLOCK) 
							 Where TSWH1.QBTimesheetID = TSWH.QBTimesheetID and TSWH1.QBTPayRollTypeID = TSWH.QBTPayRollTypeID
							 Group by TSWH1.QBTimesheetID,TSWH1.QBTPayRollTypeID)  
					FROM dbo.QBTimesheetWorkedHours  TSWH WITH(NOLOCK)
					INNER JOIN [dbo].[QBTimesheet] TS  ON  TS.QBTimesheetID  = TSWH.QBTimesheetID
					where TS.QBTimesheetID =  '+RTRIM(LTRIM(STR(@QBTimesheetID)))+'and IsDeleted = '+'0'+'
					ORDER BY  QBTimesheetID, QBTPayRollTypeID, CAST(QBTDated as DATE)
			) Books
			PIVOT (
				MAX(QBTHoursWorked) FOR QBTDated IN ('+@QBTDated+')
			) Result  ORDER BY QBTimesheetWorkedHoursID;';
             PRINT @DynamicPIVOT;
             EXEC (@DynamicPIVOT);
             EXEC Usp_GetAll_ApprovedRejectComment
                  @QBTimesheetID;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

