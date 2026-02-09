CREATE PROCEDURE [USP_Get_EmployeWorkedHours] 
	-- =============================================
	-- Author		: SANDIP PATEL
	-- Create date	: 24-02-2017
	-- Description	: 
	-- EXEC USP_Get_EmployeWorkedHours '04/02/2018', '04/30/2018'
	-- =============================================
@StartDate DATETIME = 0,
@EndDate DateTime = 0,
@Type bit = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON ;
		Declare @FilterID Int = 0;

		IF @Type = 1
		  BEGIN
			 SET @FilterID = 2 
		  END
		 ELSE
		  BEGIN 
			 SET @FilterID = 0
		  END

		;WITH CTE AS 
                     (   SELECT DISTINCT EM.EmploymentMasterID,em.CandidateID,
                                  --REPLACE(IsNULL(CM.FirstName,''),' ','') +' '+ rtrim(isnull(cm.LastName,'')) as EmployeeName,
						    EM.EmployeeId,
						    EM.EmployeeName,
								  ISNULL(QBTW.QBTHoursWorked,0) as QBTHoursWorked,
								  ISNULL(QBTP.QBTPayRollTypeText,NULL) as QBTPayRollTypeText,
								  FCM.ClientName,
								  CAST(QBTW.QBTDated as DATE) QBTDated
                           FROM QBTimesheet QBT WITH(NOLOCK) 
								   Left join dbo.QBTimesheetWorkedHours QBTW  WITH(NOLOCK) ON QBTW.QBTimesheetID = QBT.QBTimesheetID 
								   Left join dbo.QBTPayRollTypeMaster QBTP  WITH(NOLOCK) ON QBTP.QBTPayRollTypeID = QBTW.QBTPayRollTypeID
								   inner join EmploymentMaster EM WITH(NOLOCK) ON em.EmploymentMasterID = QBT.EmploymentMasterID
								   inner join CandidateMaster CM WITH(NOLOCK) ON        CM.CandidateID=EM.CandidateID 
									INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = QBT.ClientID
									Inner Join EmploymentOfferAcceptedTXN EOAT WITH(NOLOCK) ON EOAT.EmploymentMasterID = EM.EmploymentMasterID
									Inner Join OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedTXNID = EOAT.OfferAcceptedTXNID
									Inner Join OfferAcceptedMaster OAM WITH(NOLOCK) ON OAM.OfferAcceptedID = OAT.OfferAcceptedID
								   --inner join ClientMaster CLM  WITH(NOLOCK) ON CLM.ClientID = QBT.ClientID
                           WHERE (CAST(QBTW.QBTDated as DATE)  BETWEEN  @StartDate AND @EndDate OR QBTW.QBTDated IS NULL)
						   AND QBTW.IsDeleted = 0
						   AND OAM.ContractTypeID <>  @FilterID
                           --AND EM.EmploymentMasterID = 2702

							UNION ALL 

						 SELECT  DISTINCT  EM.EmploymentMasterID,em.CandidateID,
                                            --REPLACE(IsNULL(CM.FirstName,''),' ','') +' '+ rtrim(isnull(cm.LastName,'')) as EmployeeName,
								    EM.EmployeeId,
						    EM.EmployeeName,
                           0 as QBTHoursWorked,
                           '' as QBTPayRollTypeText,
                           FCM.ClientName,
                           NULL  QBTDated
                                   FROM OfferAcceptedMaster OAM WITH(NOLOCK)
                                    INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.OfferAcceptedID = OAM.OfferAcceptedID
                                    INNER JOIN EmploymentOfferAcceptedTXN EOAT WITH(NOLOCK) ON EOAT.OfferAcceptedTXNID = OAT.OfferAcceptedTXNID
									LEFT OUTER JOIN (SELECT EmploymentOATXNID,EmploymentExpectedEndDate AS EEDate,
														ROW_NUMBER() OVER(PARTITION BY EmploymentOATXNID ORDER BY ModifiedDate desc)destrank
														FROM EmploymentEnd) enddate ON enddate.EmploymentOATXNID = EOAT.EmploymentOATXNID and enddate.destrank = 1
                                    INNER JOIN EmploymentMaster EM WITH(NOLOCK) ON     EOAT.EmploymentMasterID = EM.EmploymentMasterID
                                    INNER JOIN CandidateMaster CM WITH(NOLOCK) ON     CM.CandidateID=EM.CandidateID
                                    LEFT JOIN QBTimesheet QBT WITH(NOLOCK) ON QBT.EmploymentMasterID = EM.EmploymentMasterID
                                    INNER JOIN MultipleSelection MS  WITH(NOLOCK) ON MS.MultipleSelectionID = OAT.MultipleSelectionID
                                    INNER JOIN SingleSelection SS  WITH(NOLOCK) ON ss.SelectionID = MS.SelectionID
                                    INNER JOIN Selection S  WITH(NOLOCK) ON S.SelectionID = SS.SelectionID
                                    INNER JOIN RequirementMaster RM WITH(NOLOCK)  ON RM.RequirementID = S.RequirementID
									INNER JOIN FinanceSourceProsClientMapping FSCM WITH(NOLOCK) ON FSCM.ClientID = RM.ClientID
									INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = FSCM.FinanceClientID
                                    --INNER JOIN ClientMaster CLM  WITH(NOLOCK) ON CLM.ClientID = RM.ClientID
                           WHERE --(QBT.EmploymentMasterID IS NULL OR QBT.EmploymentMasterID IS NOT NULL ) AND 
									--(CAST(enddate.EEDate as Date) <= @EndDate)
									(@StartDate >= (Cast(OAM.OfferAcceptedStartDate AS Date))) AND
									(@EndDate <= (Cast(enddate.EEDate AS Date)))
									AND OAM.ContractTypeID <>  @FilterID
									--AND CLM.ClientAccountTypeID = 1
									--AND CLM.ClientID <> 110
						   )			

				SELECT ClientName,EmployeeId, EmployeeName,  ISNULL([Salary],0) [Salary],ISNULL([Sick Salary],0)[Sick Salary],ISNULL([Vacation Salary],0)[Vacation Salary],ISNULL([Adjustment from last payroll],0)[Adjustment from last payroll],ISNULL([Adjustment of OT],0)[Adjustment of OT],ISNULL([Adjustment of OT of Raise],0)[Adjustment of OT of Raise],ISNULL([Adjustment of Raise],0)[Adjustment of Raise],ISNULL([Double Time Pay],0)[Double Time Pay],ISNULL([Hourly Rate],0)[HourlyRate],ISNULL([Overtime Hourly Rate],0)[OvertimeHourlyRate],ISNULL([Sick Hourly Rate],0)[Sick Hourly Rate],ISNULL([Travel Rate],0)[Travel Rate],ISNULL([Vacation Hourly Rate],0)[Vacation Hourly Rate]
				 FROM 
				(
							   
							SELECT
								ClientName,
								EmployeeId,						    
								 EmployeeName,
								  QBTPayRollTypeText, 
								  --[dbo].[CountHourMinute](SUM(DBO.udf_DurationToMinutes(QBTHoursWorked))) TotalHoursWorked 
								  QBTHoursWorked AS TotalHoursWorked 
							FROM CTE 
							 
				)AS SS
				pivot
				(
					SUM(TotalHoursWorked) FOR  QBTPayRollTypeText IN ([Salary],[Sick Salary],[Vacation Salary],[Adjustment from last payroll],[Adjustment of OT],[Adjustment of OT of Raise],[Adjustment of Raise],[Double Time Pay],[Hourly Rate],[Overtime Hourly Rate],[Sick Hourly Rate],[Travel Rate],[Vacation Hourly Rate])
				)AS SS


		SET NOCOUNT OFF ;
	END TRY
	BEGIN CATCH
		 IF @@TRANCOUNT > 0
		  EXEC uspErrorHandling
	END CATCH

END

GO

