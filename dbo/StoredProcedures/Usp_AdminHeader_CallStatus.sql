
CREATE PROCEDURE [Usp_AdminHeader_CallStatus]
	/*
Author		: Haresh
Created On	: 25/08/2015
Description	: AdminHeader CallStatus details...............
Parameters	: 
		EXEC  [dbo].[Usp_AdminHeader_CallStatus]
				@PageNo = 1,
				@PageSize = 500,
				@StartDate = N'2015-07-01',
				@EndDate = N'2015-08-26',
				@LocationID = 1
				
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@LocationID INT  = 1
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

		SET @firstRecord = (@pageNo - 1) * @PageSize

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
			END 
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

		
		SELECT COUNT(cct.CandidateCallConversationTxnID) OVER () TotalCount
			,RM.RequirementCode
			,ISNULL(nullif(CONCAT (
						cm.FirstName
						,' '
						,NULLIF(CONCAT (
								cm.LastName
								,' '
								), ' ')
						), ''), cm.EMAIL) AS CandidateName
			,CCT.ContactNumber
			,cct.RequirementID
			,cct.CandidateID
			,um.DisplayUserName
			,cct.CandidateCallConversationDate
			,cct.CandidateCallConversationTxnID
			,cc.CallSummary
		FROM dbo.CandidateCallConversationTxn CCT WITH (NOLOCK)
		INNER JOIN CallConversation Cc WITH (NOLOCK) ON cc.CallConversationID = cct.CallConversationID
		INNER JOIN CandidateMaster CM WITH (NOLOCK) ON cm.CandidateID = cct.CandidateID
		INNER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = cct.RequirementID
		INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = CCT.UserID
		INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=cct.RequirementID
		INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
		WHERE CAST(cct.CandidateCallConversationDate AS DATE) BETWEEN CAST(ISNULL(@StartDate, cct.CandidateCallConversationDate) AS DATE)
				AND CAST(ISNULL(@EndDate, cct.CandidateCallConversationDate) AS DATE)
		ORDER BY cct.CandidateCallConversationTxnID ASC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);

		DROP TABLE #UserByLocation
		DROP TABLE #ClientAccountRequirment

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

