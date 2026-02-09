CREATE PROCEDURE [Beta_Usp_Report_TimeTracking]
 -- =============================================    
 -- Author  : Shailesh Desai    
 -- Create date : 26-Dec-2024  
 -- Description : get specified Timecard report summary.....    
 --Parameters : Exec [Beta_Usp_Report_TimeTracking] 2017,8      
 -- =============================================    
 

--,@ClientID INT=NULL
@PageNo INT=1
,@PageSize INT=10	
,@StartDate DATETIME = NULL
,@EndDate DATETIME = NULL
,@CompanyID TINYINT=0	
,@CountryID INT=0    

AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
    
	DECLARE @firstRecord INT;

		IF @PageSize IS NULL
               SET @PageSize = 20;

        SET @firstRecord = (@pageNo - 1) * @pageSize;

		IF @StartDate IS NULL
			SET @StartDate = DATEADD(q, DATEDIFF(q, 0, GETDATE()), 0) --startdate of current quarter

		IF @EndDate IS NULL
			SET @EndDate = DATEADD(dd, - 1, DATEADD(qq, DATEDIFF(qq, 0, GETDATE()) + 1, 0)) --enddate of current quarter

		;WITH Punches AS (
			SELECT CM.CandidateId,
				ConsultantName = ISNULL(NULLIF(CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')), ''), CM.EMAIL),
				CLM.ClientName AS EmployerName,
				TCM.TimecardID,
				TCM.TimeCardClientID,
				PT.PunchTypeID,
				MPT.PunchDateTime,
				CAST(MPT.PunchDateTime AS DATE) AS PunchDate,  -- Extract only the date part
				ROW_NUMBER() OVER (PARTITION BY CM.CandidateId, TCM.TimecardID, PT.PunchTypeID ORDER BY MPT.PunchDateTime) AS RowNum
			FROM MemberPunchTxn MPT WITH (NOLOCK)
				INNER JOIN PunchTypeMaster PT WITH (NOLOCK) ON MPT.PunchTypeID = PT.PunchTypeID
				LEFT JOIN TimeCardMaster TCM WITH (NOLOCK) ON TCM.TimecardID = MPT.TimecardID
				LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateId = TCM.MemberID
				LEFT JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = TCM.TimeCardClientID
			WHERE CAST(MPT.PunchDateTime AS DATE) BETWEEN @StartDate AND @EndDate
		)
		SELECT CandidateId,
			ConsultantName,
			EmployerName,
			TimecardID,
			TimeCardClientID,
			-- Pivot each PunchTypeID into a separate column based on RowNum
			MAX(CASE WHEN PunchTypeID = 1 THEN PunchDateTime END) AS InTime,
			MAX(CASE WHEN PunchTypeID = 2 THEN PunchDateTime END) AS MealBreakInTime,
			MAX(CASE WHEN PunchTypeID = 3 THEN PunchDateTime END) AS MealBreakOutTime,
			MAX(CASE WHEN PunchTypeID = 4 THEN PunchDateTime END) AS BreakfastInTime,
			MAX(CASE WHEN PunchTypeID = 5 THEN PunchDateTime END) AS BreakfastOutTime,
			MAX(CASE WHEN PunchTypeID = 6 THEN PunchDateTime END) AS OutTime
		FROM Punches
		WHERE RowNum = 1  -- Consider only the first occurrence for each PunchType per Candidate per Timecard
		GROUP BY 
			CandidateId,
			ConsultantName,
			EmployerName,
			TimecardID,
			TimeCardClientID,
			PunchDate
		HAVING COUNT(DISTINCT PunchDate) = 1  -- Ensure all PunchTypes happen on the same date
		ORDER BY CandidateId, TimecardID
			OFFSET @firstRecord Rows    
			Fetch NEXT @PageSize Rows Only Option (recompile);
      
  SET NOCOUNT OFF;    
    
 END TRY    
 BEGIN CATCH     
  IF @@ERROR <> 0    
  EXEC dbo.Usperrorhandling    
 END CATCH    
END

GO

