CREATE PROCEDURE [Beta_usp_Report_MarketingActivityExport]
/*
Author: Shailesh Desai
Created On : 24-07-2023
Parameters : Exec Beta_usp_Report_MarketingActivityExport   
*/
@PageNo INT = 1
,@PageSize INT = 20
,@StartDate DATETIME =   NULL 
,@EndDate DATETIME =  NULL 
,@CompanyID TINYINT=0
,@CountryID INT=0

 AS
BEGIN
	BEGIN TRY

		IF (@CountryID = 0)
		BEGIN
			SET @CountryID = NULL
		END

		DECLARE @FilterBy INT=0
				
		IF (@StartDate IS NULL)
			BEGIN
				SET @StartDate = GETDATE();
			END
			
		IF (@EndDate IS NULL)
			BEGIN
				SET @EndDate = GETDATE();
			END
		
		SELECT CD.CandidateName,CD.Email,ISNULL(CD.Mobile,CD.Home) AS PhoneNumber,CD.CityName,CD.StateName,CD.ZIPCode,CD.TotalYears AS TotalExperience,CD.CountryName
				,1 AS Status
		from CANDIDATEMASTER CM WITH(NOLOCK)
		Inner JOIN Beta_vw_Candidate_All_Detail CD WITH(NOLOCK) ON CD.CandidateID = CM.CandidateID
		LEFT JOIN PortalNameMaster PM WITH(NOLOCK) ON PM.PortalNameID = CD.PortalNameID
		WHERE PM.PortalNameID IN(19,21) --Career Site and RTN app Count
					AND CM.CompanyID=@CompanyID
					AND CAST(CM.CreatedDate AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
					AND ((@CountryID IS NULL AND 1=1) OR (@CountryID IS NOT NULL AND CM.CountryID = @CountryID))
		UNION ALL
		
		Select CD.CandidateName,CD.Email,ISNULL(CD.Mobile,CD.Home) AS PhoneNumber,CD.CityName,CD.StateName,CD.ZIPCode,CD.TotalYears AS TotalExperience,CD.CountryName
					,2 AS Status
					FROM EventsCalendar EC2 WITH(NOLOCK)
					Inner Join EventsFollowUp EF2 WITH(NOLOCK) ON EF2.EventsCalendarID = EC2.EventsCalendarID
					Inner Join Selection SS2 WITH(NOLOCK) ON SS2.SelectionID = EF2.SelectionID
					INNER JOIN MultipleSelection MS2 WITH(NOLOCK) ON MS2.SelectionID = SS2.SelectionID
					Inner JOIN Beta_vw_Candidate_All_Detail CD WITH(NOLOCK) ON CD.CandidateID = SS2.CandidateID
					WHERE MS2.ActionTaken = 1 AND EF2.FollowUpTypeID = 10
					AND CAST(EC2.CreatedDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, EC2.CreatedDate) AS DATE) AND CAST(ISNULL(@EndDate, EC2.CreatedDate) AS DATE)
				
		UNION ALL

		SELECT CD.CandidateName,CD.Email,ISNULL(CD.Mobile,CD.Home) AS PhoneNumber,CD.CityName,CD.StateName,CD.ZIPCode,CD.TotalYears AS TotalExperience,CD.CountryName
				,3 AS Status
		from CANDIDATEMASTER CM WITH(NOLOCK)
		Inner JOIN Beta_vw_Candidate_All_Detail CD WITH(NOLOCK) ON CD.CandidateID = CM.CandidateID
		INNER JOIN CandidateLoginTxn CLT WITH(NOLOCK) ON CLT.CandidateID = CM.CandidateID
		WHERE CAST(CLT.LoginTimeStamp AS DATE) BETWEEN CAST(@StartDate AS DATE) AND CAST(@EndDate AS DATE)
					AND ((@CountryID IS NULL AND 1=1) OR (@CountryID IS NOT NULL AND CM.CountryID = @CountryID))
		
		UNION ALL

		SELECT CD.CandidateName,CD.Email,ISNULL(CD.Mobile,CD.Home) AS PhoneNumber,CD.CityName,CD.StateName,CD.ZIPCode,CD.TotalYears AS TotalExperience,CD.CountryName
				,4 AS Status
		from CANDIDATEMASTER CM WITH(NOLOCK)
		Inner JOIN Beta_vw_Candidate_All_Detail CD WITH(NOLOCK) ON CD.CandidateID = CM.CandidateID
		Inner JOIN JobAlertMaster JAM WITH(NOLOCK) ON JAM.Email = CM.Email		
		WHERE CAST(JAM.CreatedDate AS DATE) BETWEEN  CAST(ISNULL(@StartDate, JAM.CreatedDate) AS DATE) AND CAST(ISNULL(@EndDate, JAM.CreatedDate) AS DATE)
		AND ((@CountryID IS NULL AND 1=1) OR (@CountryID IS NOT NULL AND CM.CountryID = @CountryID))

		SET NOCOUNT OFF
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

