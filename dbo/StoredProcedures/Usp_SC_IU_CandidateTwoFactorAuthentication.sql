
CREATE PROCEDURE [Usp_SC_IU_CandidateTwoFactorAuthentication]
-- =============================================
-- Author		: Vishakha Thorave
-- Create date	: 14/02/2024
-- Description	: Enable two way Authentication for candidates
-- EXEC command	: Exec [Usp_SC_IU_CandidateTwoFactorAuthentication] 
-- =============================================
-- Add the parameters for the stored procedure here		
@CandidateID AS INT = NULL,
@IsActivate  BIT = 0,
@IsUsingEmail BIT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @ID INT;		
		
		IF(EXISTS (SELECT 1 FROM CandidateTwoFactorAuthentication WITH(NOLOCK) WHERE CandidateID = @CandidateID))
			BEGIN				
					UPDATE [dbo].[CandidateTwoFactorAuthentication]
					SET IsActivate = @IsActivate
						,IsUsingEmail=@IsUsingEmail
					 WHERE CandidateID = @CandidateID		
			END;
		ELSE
			BEGIN				
					INSERT [dbo].[CandidateTwoFactorAuthentication](IsActivate,IsUsingEmail,CandidateID)
					 VALUES(@IsActivate,@IsUsingEmail,@CandidateID)	
			END;
		SELECT IDENT_CURRENT('dbo.CandidateTwoFactorAuthentication');
	END TRY
	BEGIN CATCH
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

