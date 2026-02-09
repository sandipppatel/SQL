

CREATE PROCEDURE [USP_SC_GetEmployeeWeeklyWorkedSummary] 
-- --=============================================
--	--Author		: Sunil Patel
--	--Create date	: 28th Nov 2022
--	--Description	: Get Week Wise Employee worked hour summary
--	--Parameters	: Exec USP_SC_GetEmployeeWeeklyWorkedSummary 2815,2023,16
-- --=============================================
@EmploymentMasterID INT = 0,
@Year               INT = 0,
@WeekNo             INT = 0
--@ClientID           INT             = 0,
--@CandidateID           INT             = 0,
--@RequirementID           INT             = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
            IF @Year = 0
                 BEGIN
                     SET @Year = YEAR(GETDATE());
                 END;
             SELECT TimesheetID=QBTimesheetID,
                    TS.EmploymentMasterID,
                    --,QBTNotes
                    --,QBTIsBillable
                    TS.ClientID,
                    QBTWeekNo,
                    QBTYear AS Year,
					FCM.Weekend AS WeekEnd,
                    TimesheetStatus = CASE
                                          WHEN EXISTS
								 (
									 SELECT 1
									 FROM QBTimesheetWorkedHours QBTWH WITH (NOLOCK)
										  INNER JOIN QBTimesheet QBT WITH (NOLOCK) ON QBT.QBTimesheetID = QBTWH.QBTimesheetID
									 WHERE EmploymentMasterID = @EmploymentMasterID
										   AND QBTYear = @Year
										   AND QBTWeekNo = @WeekNo
										   AND EXISTS
									 (
										 SELECT 1
										 FROM InvoiceDetail I WITH (NOLOCK)
										 WHERE CHARINDEX(CONVERT( VARCHAR, QBTWH.QBTimesheetWorkedHoursID), I.QBTimesheetWorkedHoursID) > 0
									 )
								 )
                                          THEN 'Invoice'
                                          WHEN EXISTS
											 (
												 SELECT 1
												 FROM QBTimesheetApprovedTxn WITH (NOLOCK)
												 WHERE QBTimesheetID IN
												 (
													 SELECT QBTimesheetID
													 FROM QBTimesheet WITH (NOLOCK)
													 WHERE EmploymentMasterID = @EmploymentMasterID
														   AND QBTYear = @Year
														   AND QBTWeekNo = @WeekNo
												 )
											 )
                                          THEN 'Approved'
                                          WHEN EXISTS
											 (
												 SELECT 1
												 FROM QBTimesheetRejectTxn WITH (NOLOCK)
												 WHERE QBTimesheetID IN
												 (
													 SELECT QBTimesheetID
													 FROM QBTimesheet WITH (NOLOCK)
													 WHERE EmploymentMasterID = @EmploymentMasterID
														   AND QBTYear = @Year
														   AND QBTWeekNo = @WeekNo
												 )
													   AND IsReject = 1
											 )
                                          THEN 'Rejected'
                                          WHEN EXISTS
											 (
												 SELECT 1
												 FROM QBTimesheet WITH (NOLOCK)
												 WHERE EmploymentMasterID = @EmploymentMasterID
													   AND QBTYear = @Year
													   AND QBTWeekNo = @WeekNo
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
										 WHERE QBTimesheetID IN
										 (
											 SELECT QBTimesheetID
											 FROM QBTimesheet WITH (NOLOCK)
											 WHERE EmploymentMasterID = @EmploymentMasterID
												   AND QBTYear = @Year
												   AND QBTWeekNo = @WeekNo
										 )
									 ) > 0
                                           THEN
											 (
												 SELECT TOP 1 [Description]
												 FROM QBTimesheetApprovedTxn WITH (NOLOCK)
												 WHERE QBTimesheetID IN
												 (
													 SELECT QBTimesheetID
													 FROM QBTimesheet WITH (NOLOCK)
													 WHERE EmploymentMasterID = @EmploymentMasterID
														   AND QBTYear = @Year
														   AND QBTWeekNo = @WeekNo
												 )
												 ORDER BY QBTimesheetApprovedTxnID DESC
											 )
                                           WHEN EXISTS
											 (
												 SELECT 1
												 FROM QBTimesheetRejectTxn WITH (NOLOCK)
												 WHERE QBTimesheetID IN
												 (
													 SELECT QBTimesheetID
													 FROM QBTimesheet WITH (NOLOCK)
													 WHERE EmploymentMasterID = @EmploymentMasterID
														   AND QBTYear = @Year
														   AND QBTWeekNo = @WeekNo
												 )
													   AND IsReject = 1
											 )
                                           THEN
												 (
													 SELECT TOP 1 [Description]
													 FROM QBTimesheetRejectTxn WITH (NOLOCK)
													 WHERE QBTimesheetID IN
													 (
														 SELECT QBTimesheetID
														 FROM QBTimesheet WITH (NOLOCK)
														 WHERE EmploymentMasterID = @EmploymentMasterID
															   AND QBTYear = @Year
															   AND QBTWeekNo = @WeekNo
													 )
													 ORDER BY QBTimesheetRejectTxnID DESC
												 )
                                           ELSE NULL
                                       END,
                    CostCenterNumber = CCN.CostCenterNumber
					,EmployeeSID = CCN.EmployeeSID    
             FROM [dbo].[QBTimesheet] TS WITH (NOLOCK)
			 Inner Join FinanceClientMaster FCM WITH (NOLOCK) ON FCM.FinanceClientID = TS.ClientID
			 INNER JOIN EmploymentMaster EM WITH (NOLOCK) ON EM.EmploymentMasterID = TS.EmploymentMasterID
			 LEFT JOIN CandidateEffectiveBillRate CBR WITH(NOLOCK) ON CBR.EmploymentMasterID = EM.EmploymentMasterID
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
             WHERE TS.EmploymentMasterID = @EmploymentMasterID
                   AND QBTYear = @Year
                   AND QBTWeekNo = @WeekNo;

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
                 WHERE TS.EmploymentMasterID = @EmploymentMasterID
                       AND TS.QBTYear = @Year
                       AND TS.QBTWeekNo = @WeekNo
             ) QBTimesheetWorkedHours
             ORDER BY QBTimesheetID,
                      CAST(QBTDated AS DATE);
             DECLARE @DynamicPIVOT AS VARCHAR(MAX)= '';

             ----SELECT @DynamicPIVOT = 'SELECT QBTimesheetID,EmploymentMasterID,QBTPayRollTypeID,QBTNotes,QBTIsBillable, ClientID,  ' + @QBTDated + 
             SELECT @DynamicPIVOT = 'SELECT QBTimesheetID as TimesheetID,ClientID,QBTPayRollTypeID as PayRollTypeID,QBTNotes as Notes,QBTIsBillable,'+@QBTDated+', (TotalHrs) TotalHrs FROM (
				SELECT TOP 1000000  TS.QBTimesheetID,EmploymentMasterID,QBTPayRollTypeID, TSWH.QBTNotes, TSWH.QBTIsBillable,TSWH.IsDeleted,TS.ClientID, Convert(Varchar(3), Datename(dw,CAST(QBTDated as DAte))) + ''Hours'' QBTDated, TSWH.QBTHoursWorked, TS.QBTWeekNo,
				 TotalHrs =   (Select sum((TSWH1.QBTHoursWorked))
							 FROM dbo.QBTimesheetWorkedHours  TSWH1 WITH(NOLOCK)
							 INNER JOIN [dbo].[QBTimesheet] TS1 WITH(NOLOCK)  ON  TS1.QBTimesheetID  = TSWH1.QBTimesheetID 
							 Where TSWH1.QBTimesheetID = TSWH.QBTimesheetID and TSWH1.QBTPayRollTypeID = TSWH.QBTPayRollTypeID
							 AND TS1.EmploymentMasterID =  '+RTRIM(LTRIM(STR(@EmploymentMasterID)))+' and TS1.QBTYear = '+RTRIM(LTRIM(STR(@Year)))+' and TS1.QBTWeekNo = '+RTRIM(LTRIM(STR(@WeekNo)))+' and IsDeleted = '+'0'+'
							 Group by TSWH1.QBTimesheetID, TSWH1.QBTPayRollTypeID, TS1.QBTimesheetID, TS1.QBTYear) , 
				QBTimesheetWorkedHoursID = (Select Max(TSWH1.QBTimesheetWorkedHoursID)
							 FROM dbo.QBTimesheetWorkedHours  TSWH1 WITH(NOLOCK) 
							 Where TSWH1.QBTimesheetID = TSWH.QBTimesheetID and TSWH1.QBTPayRollTypeID = TSWH.QBTPayRollTypeID
							 Group by TSWH1.QBTimesheetID,TSWH1.QBTPayRollTypeID)  
					FROM dbo.QBTimesheetWorkedHours  TSWH WITH(NOLOCK)
					INNER JOIN [dbo].[QBTimesheet] TS  ON  TS.QBTimesheetID  = TSWH.QBTimesheetID
					where TS.EmploymentMasterID =  '+RTRIM(LTRIM(STR(@EmploymentMasterID)))+' and TS.QBTYear = '+RTRIM(LTRIM(STR(@Year)))+' and TS.QBTWeekNo = '+RTRIM(LTRIM(STR(@WeekNo)))+' and IsDeleted = '+'0'+'
					ORDER BY  QBTimesheetID, QBTPayRollTypeID, CAST(QBTDated as DATE)
			) Books
			PIVOT (
				MAX(QBTHoursWorked) FOR QBTDated IN ('+@QBTDated+')
			) Result  ORDER BY QBTimesheetWorkedHoursID;';
 

             --print @DynamicPIVOT

             EXEC (@DynamicPIVOT);

		   DECLARE @QBTimesheetID INT = 0 
		   SET @QBTimesheetID = (SELECT TOP 1 QBTimesheetID AS TimesheetID
                     FROM QBTimesheet WITH (NOLOCK)
                     WHERE EmploymentMasterID = @EmploymentMasterID
                           AND QBTYear = @Year
                           AND QBTWeekNo = @WeekNo)
		   --EXEC Usp_GetAll_ApprovedRejectComment
     --             @QBTimesheetID



			  ;WITH CTE AS (
		
			 SELECT TimesheetID = QBTimesheetID					
						,UM.DisplayUserName						
						,[Date] = RejectDate 
						,Description AS Comment
						,'Rejected' AS Status
			 FROM QBTimesheetRejectTxn QBR WITH(NOLOCK)
			 INNER JOIN Usermaster UM WITH(NOLOCK) ON UM.UserID = QBR.RejectBy
			 WHERE QBTimesheetID = @QBTimesheetID

			 UNION ALL

			 SELECT TimesheetID = QBTimesheetID
					,UM.DisplayUserName					
					,[Date] = ApprovedDate  
					,Description AS Comment
					,'Approved' AS Status
			 FROM QBTimesheetApprovedTxn QBA WITH(NOLOCK)
			 INNER JOIN Usermaster UM WITH(NOLOCK) ON UM.UserID = QBA.ApprovedBy
			 WHERE QBTimesheetID = @QBTimesheetID
			 )
			 
			 SELECT * FROM CTE ORDER BY [Date] DESC;






				Exec [USP_SC_GetEmployeeTimeSheetExpenses]  @QBTimesheetID

             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
     END;

GO

