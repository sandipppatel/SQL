
CREATE PROCEDURE[Usp_SC_Jobseeker_Get_ConnectedProviderDetails]
-- =============================================
-- Author		: Nevish
-- Create date	: 05-07-2023
-- Description	: Get Candidate Company Details
-- =============================================
@CandidateCompanyID int = 0
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;	
	BEGIN	
		Declare @CompanyID INT = 0,
		@CandidateID INT = 0;
		SELECT @CompanyId = CompanyID, @CandidateID = CandidateID  
		FROM CandidateCompanyMaster  WITH (NOLOCK) 
		WHERE CandidateCompanyID = @CandidateCompanyID;
			
		SELECT CCM.CandidateCompanyID, UM.UserID AS ApprovedBy, UM.UserEmail AS ProviderEmail, CPM.CompanyName
				, CONCAT(CM.FirstName, ' ', NULLIF(CONCAT(CM.LastName, ' '), ' ')) AS CandidateName
				, CM.Email as CandidateEmail
				, RTRIM(LTRIM(CONCAT(CM.CityName, ' ', CM.StateName, ' - ', CM.ZipCode))) As Address
				, CM.Mobile
		FROM CandidateCompanyMaster CCM WITH (NOLOCK)
			INNER JOIN (SELECT TOP 1 UserID, UserEmail, CompanyID FROM UserMaster WITH (NOLOCK)
						WHERE CompanyID = @CompanyID 
						ORDER BY UserID ASC) as UM ON CCM.CompanyID = UM.CompanyId
			INNER JOIN vw_SC_CandidateBasicDetail CM WITH (NOLOCK) ON CCM.CandidateID = CM.CandidateID
			INNER JOIN CompanyMaster CPM WITH (NOLOCK) ON CCM.CompanyID = CPM.CompanyID
		WHERE CCM.CandidateCompanyID = @CandidateCompanyID;
	END	     
END TRY       
		BEGIN CATCH
			EXEC dbo.uspErrorHandling 
END CATCH;
END

GO

