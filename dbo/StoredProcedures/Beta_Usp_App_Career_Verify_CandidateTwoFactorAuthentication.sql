CREATE PROCEDURE [Beta_Usp_App_Career_Verify_CandidateTwoFactorAuthentication]
-- =============================================
-- Author:		Surbhi Yadav
-- Create date: 12 JAN 2021
-- Description:	Validate validation code
-- Parameters : Exec [Beta_Usp_App_Career_Verify_CandidateTwoFactorAuthentication] 1243160,685152,0 
--==============================================
@CandidateID   AS INT = NULL,
@Code          AS NVARCHAR(10) = NULL,
@ExpiredMinute AS INT = 0
AS
BEGIN
	DECLARE @Exists BIT = 0
	
	SET NOCOUNT ON;
	BEGIN TRY		
		
		IF @ExpiredMinute=0 OR @ExpiredMinute IS NULL
			BEGIN
				SELECT @ExpiredMinute=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=1 AND KeyText='TwoFactor.VerificationCode.ExpiredMinute'
			END


			IF (EXISTS(SELECT 1 FROM CandidateTwoFactorAuthentication CFA WITH(NOLOCK) 
				WHERE CFA.Code = @Code AND CFA.CandidateID = @CandidateID 
		        AND DATEADD(mi, @ExpiredMinute, CFA.DateGeneratedUtc) >= getutcdate()))
		        
	 			BEGIN
					 SET @Exists = 1	
					 SELECT  @Exists AS IsValid,* FROM dbo.UDF_GetSPStatusAndMessage(1, 235);
						
					END
				ELSE
					BEGIN
					SET @Exists = 0
					SELECT  @Exists AS IsValid,* FROM dbo.UDF_GetSPStatusAndMessage(0, 236);
		         END
			
		END TRY
		BEGIN CATCH
			IF @@TRANCOUNT > 0
				ROLLBACK TRANSACTION;
				SELECT * FROM dbo.UDF_GetSPStatusAndMessage(0, 237);
			EXEC uspErrorHandling;
		END CATCH;
SET NOCOUNT OFF;
END

GO

