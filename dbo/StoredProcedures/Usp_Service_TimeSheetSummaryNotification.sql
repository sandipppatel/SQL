
CREATE PROCEDURE [Usp_Service_TimeSheetSummaryNotification] 
/*
	Author		:	Shailesh Desai
	Update date	:	21-Aug-2017
	Description	:	Get Entered TimeSheet Details Send...................
 	Parameters	:	Exec [Usp_Service_TimeSheetSummaryNotification]
*/
--Declare
	--@StartDate DATETIME = NULL -- '2016-01-01 00:00:00.000'
	--,@EndDate DATETIME = NULL -- '2016-12-01 00:00:00.000'
AS       
BEGIN          
	BEGIN          
	BEGIN TRY		
		SET NOCOUNT ON

		DECLARE @QBTWeekNo int = 0

		SET @QBTWeekNo = CAST(LTRIM(STR(CASE WHEN 7-datepart(dw,dateadd(dd,1,dateadd(yy,datediff(yy,0,getdate()-7),0))) < 2 
						THEN datepart(wk,getdate()-7) ELSE datepart(wk,getdate()-7) END)) as INT) 


		Select ROW_NUMBER() OVER (ORDER BY QBti.ClientID ASC) AS 'Rownum'
				,FCMM.ClientName 
				,TimesheetNotEntered = ((
							 SELECT COUNT(1)
									FROM EmploymentMaster  AS EM WITH (NOLOCK)  
									inner join CandidateMaster CM WITH(NOLOCK)	on CM.CandidateID=EM.CandidateID 
									inner join Selection S WITH(NOLOCK) on S.CandidateID=CM.CandidateID
									inner join SingleSelection SS WITH(NOLOCK)	on S.SelectionID=SS.SelectionID
									inner join MultipleSelection MS WITH(NOLOCK) on MS.SelectionID=S.SelectionID
									inner join RequirementMaster RM WITH(NOLOCK) on RM.RequirementID = S.RequirementID
									INNER JOIN FinanceSourceProsClientMapping FSCM WITH(NOLOCK) ON FSCM.ClientID = RM.ClientID
									INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = FSCM.FinanceClientID
									--inner join ClientMaster CL WITH(NOLOCK) on CL.ClientID = RM.ClientID
									inner join OfferAcceptedTXN OAT WITH(NOLOCK) on OAT.MultipleSelectionID=MS.MultipleSelectionID
									inner join OfferAcceptedMaster OAM WITH(NOLOCK) on OAM.OfferAcceptedID=OAT.OfferAcceptedID
									left outer join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK) on EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
									inner join HiringStatusMaster HSM WITH(NOLOCK) on HSM.HiringStatusID=OAM.HiringStatusID
									LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
									Where not exists (Select 1 from  QBTimesheet AS QB WITH (NOLOCK) where QB.EmploymentMasterID = EM.EmploymentMasterID									
									AND	QB.QBTWeekNo = @QBTWeekNo AND QBTYear = Year(getdate()-7))
									And SS.ActionID=7	and MS.ActionTaken=7  
									and  HSM.HiringStatusID = 2  
									and EmploymentProjectStatusMasterID in (1) 
									--and CL.ClientAccountTypeID = 1
									AND FCM.FinanceClientID = FCMM.FinanceClientID
									AND 
											(
											(WEEKEND = 'Saturday' AND (CAST(OAM.OfferAcceptedEndDate AS DATE) >= CAST(GETDATE()-11 AS DATE)
											AND CAST(OAM.OfferAcceptedStartDate AS DATE) <= CAST(GETDATE()-5 AS DATE)))
											OR
											(WEEKEND = 'Sunday' AND  (CAST(OAM.OfferAcceptedEndDate AS DATE) >= CAST(GETDATE()-10 AS DATE)
											AND CAST(OAM.OfferAcceptedStartDate AS DATE) <= CAST(GETDATE()-4 AS DATE)))
											OR
											(WEEKEND = 'Friday' AND  (CAST(OAM.OfferAcceptedEndDate AS DATE) >= CAST(GETDATE()-12 AS DATE)
											AND CAST(OAM.OfferAcceptedStartDate AS DATE) <= CAST(GETDATE()-5 AS DATE)))
											)									
									))

				,TimeSheetNotApproved = (Select count(distinct EmploymentMasterID)  FROM  QBTimesheet AS QBT WITH (NOLOCK)
									INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = QBT.ClientID
									--Inner Join ClientMaster CM WITH (NOLOCK) ON CM.ClientID = QBT.ClientID
									LEFT OUTER JOIN	QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QBT.QBTimesheetID = TAT.QBTimesheetID
									WHERE       (TAT.QBTimesheetID IS NULL) AND FCM.FinanceClientID = FCMM.FinanceClientID							
									AND QBT.QBTWeekNo = @QBTWeekNo AND QBTYear = Year(getdate()-7))

				,TimeSheetApproved = (Select count(distinct EmploymentMasterID) FROM  QBTimesheet AS QBTT WITH (NOLOCK)
									INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = QBTT.ClientID
									--Inner Join ClientMaster CM WITH (NOLOCK) ON CM.ClientID = QBTT.ClientID 
									INNER JOIN	QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QBTT.QBTimesheetID = TAT.QBTimesheetID
									WHERE       (TAT.QBTimesheetID IS NOT NULL) AND FCM.FinanceClientID = FCMM.FinanceClientID
									--AND CAST( QBTT.CreatedDate AS DATE) BETWEEN  CAST(dbo.Udf_GetDateByDay(isnull(cm.Weekend,'sunday'))  - 7 AS DATE) AND CAST(dbo.Udf_GetDateByDay(isnull(cm.Weekend,'sunday')) - 1 AS DATE))
									AND QBTT.QBTWeekNo = @QBTWeekNo AND QBTYear = Year(getdate()-7))

				,TotalNumberofTimecard = (SELECT COUNT(1)
											FROM EmploymentMaster  AS EM WITH (NOLOCK)  
											inner join CandidateMaster CM WITH(NOLOCK)	on CM.CandidateID=EM.CandidateID 
											inner join Selection S WITH(NOLOCK) on S.CandidateID=CM.CandidateID
											inner join SingleSelection SS WITH(NOLOCK)	on S.SelectionID=SS.SelectionID
											inner join MultipleSelection MS WITH(NOLOCK) on MS.SelectionID=S.SelectionID
											inner join RequirementMaster RM WITH(NOLOCK) on RM.RequirementID = S.RequirementID
											INNER JOIN FinanceSourceProsClientMapping FSCM WITH(NOLOCK) ON FSCM.ClientID = RM.ClientID
											INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = FSCM.FinanceClientID
											--inner join ClientMaster CL WITH(NOLOCK) on CL.ClientID = RM.ClientID
											inner join OfferAcceptedTXN OAT WITH(NOLOCK) on OAT.MultipleSelectionID=MS.MultipleSelectionID
											inner join OfferAcceptedMaster OAM WITH(NOLOCK) on OAM.OfferAcceptedID=OAT.OfferAcceptedID
											left outer join EmploymentOfferAcceptedTXN EOTxn WITH(NOLOCK) on EOTxn.OfferAcceptedTXNID=OAT.OfferAcceptedTXNID
											inner join HiringStatusMaster HSM WITH(NOLOCK) on HSM.HiringStatusID=OAM.HiringStatusID
											LEFT JOIN EmploymentProjectStatusDetail EPSD WITH(NOLOCK) ON EPSD.EmploymentOATXNID = EOTxn.EmploymentOATXNID
											Where SS.ActionID=7	and MS.ActionTaken=7  
											and  HSM.HiringStatusID = 2  
											and EmploymentProjectStatusMasterID in (1) 
											--and CL.ClientAccountTypeID = 1
											AND FCM.FinanceClientID = FCMM.FinanceClientID
											AND 
											(
											(WEEKEND = 'Saturday' AND (CAST(OAM.OfferAcceptedEndDate AS DATE) >= CAST(GETDATE()-11 AS DATE)
											AND CAST(OAM.OfferAcceptedStartDate AS DATE) <= CAST(GETDATE()-5 AS DATE)))
											OR
											(WEEKEND = 'Sunday' AND  (CAST(OAM.OfferAcceptedEndDate AS DATE) >= CAST(GETDATE()-10 AS DATE)
											AND CAST(OAM.OfferAcceptedStartDate AS DATE) <= CAST(GETDATE()-4 AS DATE)))
											OR
											(WEEKEND = 'Friday' AND  (CAST(OAM.OfferAcceptedEndDate AS DATE) >= CAST(GETDATE()-12 AS DATE)
											AND CAST(OAM.OfferAcceptedStartDate AS DATE) <= CAST(GETDATE()-5 AS DATE)))
											)
											)

			From QBTimesheet QBti WITH (NOLOCK) 
				RIGHT JOIN FinanceClientMaster FCMM WITH(NOLOCK) ON FCMM.FinanceClientID = QBti.ClientID
				--Inner Join ClientMaster CM WITH (NOLOCK) ON CM.ClientID = QBti.ClientID
				
				Group by QBti.ClientID,FCMM.ClientName,FCMM.FinanceClientID			
		
		SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END
	
	
	
END

GO

