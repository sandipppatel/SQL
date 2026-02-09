

CREATE PROCEDURE [Beta_usp_AdminHeader_EmailSent] 
/*
Author		: Haresh
Created On	: 25/08/2015
Description	: AdminHeader EmailSent details...............
*/
	@PageNo INT = 1
	,@PageSize INT = 20
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@LocationID INT = 1	
	,@ClientAccountTypeID INT=0
	,@CompanyID INT=0
	,@LogInUserID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON
		DECLARE @Inhouse INT =0
		DECLARE @InHouseClientID INT=110
		
		SELECT @Inhouse=UM.PermissionID FROM Permission P WITH(NOLOCK) 
			inner join UserPermission UM WITH(NOLOCK)
				ON UM.PermissionID=P.PermissionID 
		WHERE PermissionDescription='HumanResource-IsInHouseAccess' AND UM.UserID=@LogInUserID

		IF @PageSize IS NULL
		BEGIN
			SET @PageSize = 20
		END
		
		DECLARE @firstRecord INT
		SET @firstRecord = (@pageNo - 1) * @pageSize 

		
		IF @StartDate IS NULL
			BEGIN
				SET @StartDate = DATEADD(dd, 0, DATEDIFF(dd, 0, GETDATE()))
			END

		IF @EndDate IS NULL
			BEGIN
				SET @EndDate = GETDATE()
			END;

	 	IF @LocationID = 0 OR @LocationID IS NULL	
			BEGIN
				SET @LocationID = 1
			END;
		CREATE Table #UserByLocation(UserID int)
		
		--get  user by location
		--IF @LocationID = 1
		--	BEGIN
		--		INSERT INTO #UserByLocation
		--			SELECT UserID FROM UserMaster WITH(NOLOCK)
		--	END
		--ELSE
		--	BEGIN
		--		INSERT INTO #UserByLocation
		--			SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE LocationID=@LocationID
		--	END

		---- get requirement ats by client account
		--CREATE Table #ClientAccountRequirment(RequirementID int)
		--IF @ClientAccountTypeID=0
		--	BEGIN
		--		SET @ClientAccountTypeID=NULL
		--	END


		--INSERT INTO #ClientAccountRequirment
		--		SELECT rm.RequirementID
		--			FROM RequirementMaster RM WITH(NOLOCK) 
		--				INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID
		--			WHERE CLIENT.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,CLIENT.ClientAccountTypeID)	
		IF OBJECT_ID('tempdb..#TempResult') IS NOT NULL
			BEGIN
				DROP TABLE #TempResult;
            END;
		IF OBJECT_ID('tempdb..#FinalResult') IS NOT NULL
			BEGIN
				DROP TABLE #FinalResult;
            END;
			
		CREATE TABLE #FinalResult(EmailToCandidateID INT,cnt int);
		CREATE TABLE #TempResult(EmailToCandidateID INT);

		INSERT INTO #TempResult(EmailToCandidateID)
		SELECT ETC.EmailToCandidateID
		FROM EmailToCandidate ETC WITH (NOLOCK)		
		INNER JOIN RequirementMaster RM WITH (NOLOCK) 
				ON ETC.RequirementID=RM.RequirementID 		
		WHERE ETC.CompanyID=@CompanyID
			AND ETC.EmailSentTypeID = 2 
			AND CAST( EmailSentDate AS DATE) BETWEEN  CAST(ISNULL(@StartDate, EmailSentDate) AS DATE)
			AND CAST(ISNULL(@EndDate, EmailSentDate) AS DATE)
			AND ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
								))))
		UNION 
		SELECT  ETC.EmailToCandidateID
		FROM ArchiveDBData.Sourcepros.EmailToCandidate ETC WITH (NOLOCK)		
		INNER JOIN RequirementMaster RM WITH (NOLOCK) 
				ON ETC.RequirementID=RM.RequirementID 		
		WHERE ETC.CompanyID=@CompanyID
			AND ETC.EmailSentTypeID = 2 
			AND CAST( EmailSentDate AS DATE) BETWEEN  CAST(ISNULL(@StartDate, EmailSentDate) AS DATE)
			AND CAST(ISNULL(@EndDate, EmailSentDate) AS DATE)
			AND ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
								))))
		
		INSERT INTO #FinalResult(EmailToCandidateID,cnt)
		SELECT  EmailToCandidateID,COUNT(EmailToCandidateID) OVER() TotalCount
		FROM #TempResult
		ORDER BY EmailToCandidateID DESC Offset @firstRecord rows
		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);


		SELECT 
			FR.cnt as  TotalCount
			,ETC.EmailToCandidateID
			,ETC.EmailTo as Email
			,ETC.EmailSubject
			,EmailSentDate=CONVERT(VARCHAR(12),ETC.EmailSentDate,101)
			,RM.RequirementCode
			,UM.DisplayUserName
			,RM.RequirementID											
		FROM #FinalResult FR
			INNER JOIN  EmailToCandidate ETC WITH (NOLOCK)
				ON FR.EmailToCandidateID=ETC.EmailToCandidateID			
			INNER JOIN RequirementMaster RM WITH (NOLOCK) 
				ON ETC.RequirementID=RM.RequirementID 					
			LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=ETC.UserID
		
		UNION 
		SELECT 
			FR.cnt as  TotalCount
			,ETC.EmailToCandidateID
			,ETC.EmailTo as Email
			,ETC.EmailSubject
			,EmailSentDate=CONVERT(VARCHAR(12),ETC.EmailSentDate,101)
			,RM.RequirementCode
			,UM.DisplayUserName
			,RM.RequirementID			
		FROM #FinalResult  FR 
			INNER JOIN ArchiveDBData.Sourcepros.EmailToCandidate ETC WITH (NOLOCK)
				ON FR.EmailToCandidateID=ETC.EmailToCandidateID						
			INNER JOIN RequirementMaster RM WITH (NOLOCK) ON ETC.RequirementID=RM.RequirementID 					
			LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=ETC.UserID
			
		DROP TABLE #TempResult
		DROP TABLE #FinalResult

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

