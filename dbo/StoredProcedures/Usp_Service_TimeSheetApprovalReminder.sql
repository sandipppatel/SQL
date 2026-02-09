
CREATE PROCEDURE [Usp_Service_TimeSheetApprovalReminder] 
/*
	Author		:	Shailesh Desai
	Update date	:	21-Aug-2017
	Description	:	Get Pending TimeSheet Details For Approved...................
 	Parameters	:	Exec [Usp_Service_TimeSheetApprovalReminder]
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
								
		;With CTE AS 
		(
		Select FCM.ClientName 
				,QBti.ClientID
				,PendingTimesheet = (Select count(distinct EmploymentMasterID)  FROM     QBTimesheet AS QB WITH (NOLOCK)										
										INNER JOIN FinanceClientMaster FCM1 WITH(NOLOCK) ON FCM1.FinanceClientID = QB.ClientID
										--Inner Join ClientMaster CM1 WITH (NOLOCK) ON CM1.ClientID = QB.ClientID
									LEFT OUTER JOIN	QBTimesheetApprovedTxn AS TAT WITH (NOLOCK) ON QB.QBTimesheetID = TAT.QBTimesheetID
									WHERE       (TAT.QBTimesheetID IS NULL) AND QB.ClientID = QBti.ClientID
									--AND CAST( QB.CreatedDate AS DATE) BETWEEN  CAST(dbo.Udf_GetDateByDay(isnull(CM1.Weekend,'sunday'))  - 7 AS DATE) AND CAST(dbo.Udf_GetDateByDay(isnull(CM1.Weekend,'sunday')) - 1 AS DATE)
									AND QB.QBTWeekNo = @QBTWeekNo AND QBTYear = Year(getdate()-7)
									Group By FCM1.FinanceClientID)			
			From QBTimesheet QBti WITH (NOLOCK) 
				INNER JOIN FinanceSourceProsClientMapping FSCM WITH(NOLOCK) ON FSCM.ClientID = QBti.ClientID
				INNER JOIN FinanceClientMaster FCM WITH(NOLOCK) ON FCM.FinanceClientID = FSCM.FinanceClientID
				--Inner Join ClientMaster CM WITH (NOLOCK) ON CM.ClientID = QBti.ClientID
				Group by QBti.ClientID,FCM.ClientName
				)


				Select ROW_NUMBER() OVER (ORDER BY CTE.ClientID ASC) AS 'Rownum' 
						,CTE.ClientName
						,CTE.PendingTimesheet				
				from CTE 
				where CTE.PendingTimesheet > 0			
		
		SET NOCOUNT OFF
	END TRY       
	BEGIN CATCH
			EXEC uspErrorHandling
	END CATCH;
END
	
	
	
END

GO

