

CREATE PROCEDURE [Usp_SC_CaseManagement_GetAllTeamList] (@ClientID INT=0,@EntityID INT=0)
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT DISTINCT
		 	CandidateID AS Value, 
			CandidateName As [Text]
		FROM [CaseManagementRequest] WITH(NOLOCK)
		INNER JOIN [CaseManagementRequestType] WITH(NOLOCK) ON [CaseManagementRequest].RequestTypeID = [CaseManagementRequestType].RequestTypeID
		WHERE [CaseManagementRequestType].ClientID = @ClientID AND [CaseManagementRequest].EntityID=@EntityID
		AND CandidateName IS NOT NULL AND CandidateName <> ''
		AND CandidateID <> 0
		ORDER BY CandidateName
		
	END TRY
    BEGIN CATCH
		EXEC uspErrorHandling
	END CATCH
END

GO

