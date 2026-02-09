CREATE PROCEDURE [Beta_Usp_App_Career_IU_Activate_CandidateTwoFactorAuthentication]
-- =============================================
-- Author     :	Surbhi Yadav 
-- Create date: 11 JAN 2021
-- Description:	Generate Verification Code
-- Parameters : Exec [Beta_Usp_App_Career_IU_Activate_CandidateTwoFactorAuthentication] 1243160,1,0,0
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
		--DECLARE @Code AS NVARCHAR(10) = NULL
		
		--SELECT @Code = LEFT(CAST(RAND()*1000000000 AS INT),6)		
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
		SELECT * FROM dbo.UDF_GetSPStatusAndMessage(1, 233);
		END
		ELSE
		BEGIN
		UPDATE [dbo].[CandidateTwoFactorAuthentication]
					SET IsActivate = @IsActivate
						,IsUsingEmail=@IsUsingEmail
						,IsUsingSMS=@IsUsingSMS
					 WHERE CandidateID = @CandidateID 
		SELECT * FROM dbo.UDF_GetSPStatusAndMessage(1, 234)
		END 
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
			
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

