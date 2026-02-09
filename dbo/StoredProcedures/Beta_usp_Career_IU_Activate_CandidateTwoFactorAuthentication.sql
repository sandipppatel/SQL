
CREATE PROCEDURE [Beta_usp_Career_IU_Activate_CandidateTwoFactorAuthentication]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 15-12-2020
-- Description:	Generate Verification Code
-- Beta_usp_Career_IU_CandidateTwoFactorAuthentication 6446,003456
-- =============================================
@CandidateID AS INT = NULL
,@IsActivate  BIT=0
,@IsUsingEmail  BIT=0
,@IsUsingSMS  BIT=0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @ID INT;		
		
		IF(EXISTS (SELECT 1 FROM CandidateTwoFactorAuthentication WITH(NOLOCK) WHERE CandidateID = @CandidateID))
			BEGIN				
				BEGIN TRANSACTION;
					UPDATE [dbo].[CandidateTwoFactorAuthentication]
					SET IsActivate = @IsActivate
						,IsUsingEmail=@IsUsingEmail
						,IsUsingSMS=@IsUsingSMS
					 WHERE CandidateID = @CandidateID
				COMMIT TRANSACTION;		
			END;
		ELSE
			BEGIN				
				BEGIN TRANSACTION;
					INSERT [dbo].[CandidateTwoFactorAuthentication](IsActivate,IsUsingEmail,IsUsingSMS,CandidateID)
					 VALUES(@IsActivate,@IsUsingEmail,@IsUsingSMS,@CandidateID)
					 
				COMMIT TRANSACTION;		
			END;
		SELECT @CandidateID;
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

