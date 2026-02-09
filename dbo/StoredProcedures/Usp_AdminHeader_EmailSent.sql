

CREATE PROCEDURE [Usp_AdminHeader_EmailSent] 
/*
Author		: Haresh
Created On	: 25/08/2015
Description	: AdminHeader EmailSent details...............
Parameters	: 
		EXEC  [dbo].[Usp_AdminHeader_EmailSent]
				@PageNo = 1,
				@PageSize = 500,
				@StartDate = N'2015-07-01',
				@EndDate = N'2015-08-26',
				@Location = N'ALL',
				@StatusID = 1
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@LocationID INT = 1
	,@StatusID int=0
	,@ClientAccountTypeID INT=0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON

		IF @PageSize IS NULL
		BEGIN
			SET @PageSize = 10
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
		IF @LocationID = 1
			BEGIN
				INSERT INTO #UserByLocation
					SELECT UserID FROM UserMaster WITH(NOLOCK)
			END
		ELSE
			BEGIN
				INSERT INTO #UserByLocation
					SELECT UserID FROM UserMaster WITH(NOLOCK) WHERE LocationID=@LocationID
			END

		-- get requirement ats by client account
		CREATE Table #ClientAccountRequirment(RequirementID int)
		IF @ClientAccountTypeID=0
			BEGIN
				SET @ClientAccountTypeID=NULL
			END


		INSERT INTO #ClientAccountRequirment
				SELECT rm.RequirementID
					FROM RequirementMaster RM WITH(NOLOCK) 
						INNER JOIN ClientMaster CLIENT WITH(NOLOCK) ON RM.ClientID=CLIENT.ClientID
					WHERE CLIENT.ClientAccountTypeID=ISNULL(@ClientAccountTypeID,CLIENT.ClientAccountTypeID)	

			
		
		SELECT 
			COUNT(ETC.EmailToCandidateID) OVER() TotalCount
			,ETC.EmailToCandidateID
			,ETc.EmailTo
			,ETC.EmailSubject
			,ETC.EmailSentDate
			,RM.RequirementCode
			,isnull(UM.DisplayUserName,'--') as Sender
			,RM.RequirementID							
		FROM EmailToCandidate ETC WITH (NOLOCK)
			INNER JOIN RequirementMaster RM WITH (NOLOCK) ON ETC.RequirementID=RM.RequirementID 					
			LEFT JOIN UserMaster UM WITH (NOLOCK) ON UM.UserID=ETC.UserID
			INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=ETC.RequirementID
			INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=ETC.UserID
		Where EmailSentTypeID = @StatusID 
			AND CAST( EmailSentDate AS DATE) BETWEEN  CAST(ISNULL(@StartDate, EmailSentDate) AS DATE)
			AND CAST(ISNULL(@EndDate, EmailSentDate) AS DATE)	
			AND ((@LocationID = 1 AND 1 = 1) OR (@LocationID <> 1 AND EXISTS (SELECT 1 FROM LocationMaster where LocationID = um.LocationID and LocationID = @LocationID )))
		ORDER BY RM.RequirementID 
		Offset @firstRecord ROWS
		FETCH NEXT @pageSize ROWS ONLY OPTION (RECOMPILE);
		
		DROP TABLE #UserByLocation
		DROP TABLE #ClientAccountRequirment
		
		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

