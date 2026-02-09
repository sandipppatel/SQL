CREATE PROCEDURE [Beta_usp_Report_MarketingActivity]
/*
Author: Shailesh Desai
Created On : 24-07-2023
Parameters : Exec Beta_usp_Report_MarketingActivity   
*/
@PageNo INT = 1
,@PageSize INT = 20
,@StartDate DATETIME =   NULL 
,@EndDate DATETIME =  NULL 
,@CompanyID TINYINT=0
,@CountryID INT = 0
 AS
BEGIN
	BEGIN TRY

		IF (@CountryID = 0)
		BEGIN
			SET @CountryID = NULL
		END

		DECLARE @FilterBy INT=0
		
		declare @cnt int = 1, @firstRecord int, @varRole int  = 0
		SET @firstRecord = (@pageNo - 1) * @pageSize	
				
		IF (@StartDate IS NULL)
			BEGIN
				SET @StartDate = GETDATE();
			END
			
		IF (@EndDate IS NULL)
			BEGIN
				SET @EndDate = GETDATE();
			END
		

		SELECT (SELECT Count(0) FROM PortalNameMaster pm WITH(NOLOCK)
				LEFT JOIN CandidatePortal CP WITH(NOLOCK) ON CP.PortalNameID=pm.PortalNameID				
				LEFT JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID=CP.CandidateID				
				WHERE PM.PortalNameID IN(19,21) --Career Site and RTN app Count
					AND CP.CompanyID=@CompanyID
					AND CAST(CM.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
					AND ((@CountryID IS NULL AND 1=1) OR (@CountryID IS NOT NULL AND CM.CountryID = @CountryID)))
					AS RangamJobSeekerRegistration
				, (Select Count(0)
					FROM EventsCalendar EC2 WITH(NOLOCK)
					Inner Join EventsFollowUp EF2 WITH(NOLOCK) ON EF2.EventsCalendarID = EC2.EventsCalendarID
					Inner Join Selection SS2 WITH(NOLOCK) ON SS2.SelectionID = EF2.SelectionID
					INNER JOIN MultipleSelection MS2 WITH(NOLOCK) ON MS2.SelectionID = SS2.SelectionID
					WHERE MS2.ActionTaken = 1 AND EF2.FollowUpTypeID = 10
					AND CAST(EC2.CreatedDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, EC2.CreatedDate) AS DATE) AND CAST(ISNULL(@EndDate, EC2.CreatedDate) AS DATE)
				) AS RangamCallCandidatecallRequest
				, (SELECT Count(0) from CandidateLoginTxn CLT WITH(NOLOCK) 
					INNER JOIN CandidateMaster CM WITH(NOLOCK) ON CM.CandidateID=CLT.CandidateID
					WHERE CAST(CLT.LoginTimeStamp AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) 
					AND ((@CountryID IS NULL AND 1=1) OR (@CountryID IS NOT NULL AND CM.CountryID = @CountryID))) AS RangamJSLoginPage
				, (SELECT Count(0) FROM JobAlertMaster JAM  WITH(NOLOCK) 
					LEFT JOIN CandidateMaster CM WITH(NOLOCK) ON CM.Email=JAM.Email
					WHERE CM.CandidateID IS NOT NULL 
					AND CAST(JAM.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE) 
					AND ((@CountryID IS NULL AND 1=1) OR (@CountryID IS NOT NULL AND CM.CountryID = @CountryID))
					) AS RangamJobAlert
		

		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

