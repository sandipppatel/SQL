
CREATE PROCEDURE [Beta_usp_AdminHeader_CallStatus]
/*
Author		: Haresh
Created On	: 02/20/2020
Description	: AdminHeader CallStatus details...............
*/
	@PageNo INT = 1
	,@PageSize INT = 10
	,@StartDate DATETIME = NULL
	,@EndDate DATETIME = NULL
	,@LocationID INT  = 1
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
		
		--IF @LocationID = 0 OR @LocationID IS NULL	
		--	BEGIN
		--		SET @LocationID = 1
		--	END 
		--CREATE Table #UserByLocation(UserID int)
		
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

		
		SELECT COUNT(cct.CandidateCallConversationTxnID) OVER () TotalCount
			,RM.RequirementCode
			,ISNULL(NULLIF(CONCAT (cm.FirstName,' ',NULLIF(CONCAT (cm.LastName,' '), ' ')), ''), cm.EMAIL) AS CandidateName
			,CCT.ContactNumber
			,cct.RequirementID
			,cct.CandidateID
			,um.DisplayUserName
			,CandidateCallConversationDate=(convert(varchar(12),cct.CandidateCallConversationDate,101))
			,cc.CallSummary
		FROM dbo.CandidateCallConversationTxn CCT WITH (NOLOCK)
		INNER JOIN CallConversation Cc WITH (NOLOCK) ON cc.CallConversationID = cct.CallConversationID
		INNER JOIN CandidateMaster CM WITH (NOLOCK) ON cm.CandidateID = cct.CandidateID
		INNER JOIN RequirementMaster RM WITH (NOLOCK) ON rm.RequirementID = cct.RequirementID
		INNER JOIN UserMaster UM WITH (NOLOCK) ON um.UserID = CCT.UserID
		--INNER JOIN #ClientAccountRequirment CAR WITH(NOLOCK) ON CAR.RequirementID=cct.RequirementID
		--INNER JOIN #UserByLocation UL WITH(NOLOCK) ON UL.UserID=UM.UserID
		WHERE CCT.CompanyID=@CompanyID
			AND CAST(cct.CandidateCallConversationDate AS DATE) 
			BETWEEN CAST(ISNULL(@StartDate, cct.CandidateCallConversationDate) AS DATE)
			AND CAST(ISNULL(@EndDate, cct.CandidateCallConversationDate) AS DATE)
			AND ((@Inhouse>0 AND 1=1)
								OR( @Inhouse=0 AND 
								(RM.ClientID<>@InHouseClientID
								OR (RM.RequirementID IN (
								(select RequirementID FROM RequirementAssignTxn a Where a.RequirementID = RM.RequirementID and  a.UserID = @LogInUserID AND a.IsRequirementAssignedActive=1)
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.TeamLead= @LogInUserID
										union select RequirementID FROM RequirementUserTxn a Where a.RequirementID = RM.RequirementID and  a.AccountManager= @LogInUserID)
								))))
		ORDER BY cct.CandidateCallConversationTxnID ASC Offset @firstRecord rows

		FETCH NEXT @pageSize rows ONLY
		OPTION (RECOMPILE);

		--DROP TABLE #UserByLocation
		--DROP TABLE #ClientAccountRequirment

		SET NOCOUNT OFF
	END TRY

	BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH;
END

GO

