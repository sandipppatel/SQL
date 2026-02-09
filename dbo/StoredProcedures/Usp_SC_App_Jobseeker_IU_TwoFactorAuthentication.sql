
CREATE PROCEDURE [Usp_SC_App_Jobseeker_IU_TwoFactorAuthentication]
-- =============================================
-- Author     :	Toseef Khilji
-- Create date: 28 Feb 2024
-- Description:	Save Two Factor Authentication settings (Copy form SP)
-- Parameters : Exec [Usp_SC_App_Jobseeker_IU_TwoFactorAuthentication] 1243160,1,0,0
-- =============================================

@CandidateID   INT = NULL
,@IsActivate   BIT=0
,@IsUsingEmail BIT=0
,@IsUsingSMS   BIT=0

AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @ID INT;
        DECLARE @Status BIT = 1;

		IF @IsActivate = 1 
		BEGIN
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
					INSERT [dbo].[CandidateTwoFactorAuthentication]
					(CandidateID,
					 IsActivate,
					 IsUsingEmail,
					 IsUsingSMS
					 )
					 VALUES
					 (@CandidateID,
					 @IsActivate,
					 @IsUsingEmail,
					 @IsUsingSMS
					 )
					 
			 COMMIT TRANSACTION;		

			END;
            SELECT @Status as [Status], 'Two-factor authentication has been enabled successfully.' AS [Message];
		END
		ELSE
		BEGIN
		UPDATE [dbo].[CandidateTwoFactorAuthentication]
					SET IsActivate = @IsActivate
						,IsUsingEmail=@IsUsingEmail
						,IsUsingSMS=@IsUsingSMS
					 WHERE CandidateID = @CandidateID 
            SELECT @Status as [Status], 'Two-factor authentication has been disabled successfully.' AS [Message];
		END 
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
		SELECT *
        FROM dbo.UDF_GetSPStatusAndMessage(0, 15);	
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

