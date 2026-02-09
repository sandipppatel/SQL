
CREATE PROCEDURE [Usp_SC_Get_JobSeeker_ForgotPassword]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 21-11-2022
-- EXEC Usp_SC_Get_JobSeeker_ForgotPassword 's-1@js.com'  
-- =============================================
@UserEmail NVARCHAR(255) = '' 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY

	DECLARE @IsActive AS INT;

		IF EXISTS (SELECT TOP 1 * FROM  CandidateMaster CM WITH (NOLOCK) WHERE CM.Email = @UserEmail)
		BEGIN			
			--This logic inherited from the SourceAbled
			SET @IsActive = (CASE WHEN EXISTS ( SELECT 1 FROM CandidateFlag CF WITH (NOLOCK) LEFT JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = CF.CandidateID AND CF.FlagID IN(4) WHERE CM.Email = @UserEmail)
								THEN 0
			                    ELSE 1
			                 END);

			SELECT TOP 1
			CM.CandidateID  
			,ISNULL(CM.FirstName,'') + ' ' + ISNULL(CM.LastName,'') AS DisplayUserName
			,CM.Email
			,CM.Mobile 
			,CM.ClientID
			,CM.CompanyID
			,@IsActive AS IsActive		 
			,2 as TalentChannelID
			FROM CandidateMaster CM WITH (NOLOCK)
			WHERE CM.Email = @UserEmail  
		END;

		ELSE IF  EXISTS (SELECT TOP 1 * FROM  TalentArbor.dbo.CandidateMaster CM WITH (NOLOCK) WHERE CM.Email = @UserEmail)
		BEGIN 
			--This logic inherited from the SourceAbled
			SET @IsActive = (CASE WHEN EXISTS ( SELECT 1 FROM TalentArbor.dbo.CandidateFlag CF WITH (NOLOCK) LEFT JOIN TalentArbor.dbo.CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID = CF.CandidateID AND CF.FlagID IN(4) WHERE CM.Email = @UserEmail)
								THEN 0
			                    ELSE 1
			                 END);

			SELECT TOP 1
			CM.CandidateID  
			,ISNULL(CM.FirstName,'') + ' ' + ISNULL(CM.LastName,'') AS DisplayUserName
			,CM.Email
			,CM.Mobile 
			,CM.ClientID
			,CM.CompanyID
			,@IsActive AS IsActive		 
			,3 as TalentChannelID
			FROM TalentArbor.dbo.CandidateMaster CM WITH (NOLOCK)
			WHERE CM.Email = @UserEmail  
		END; 
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

