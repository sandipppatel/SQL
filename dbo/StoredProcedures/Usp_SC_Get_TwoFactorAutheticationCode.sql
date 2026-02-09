
CREATE PROCEDURE [Usp_SC_Get_TwoFactorAutheticationCode]
-- =============================================
-- Author		: Vishakha Thorave
-- Create date	: 16-02-2024
-- Description	: Generate Two Factor Authetication Code
-- EXEC command	: Exec [Usp_SC_Get_TwoFactorAutheticationCode] 
-- =============================================
-- Add the parameters for the stored procedure here		
@CandidateID int = 0 
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from

             SET NOCOUNT ON;            
			            
             DECLARE  
			   @RandTwoFactorAutheticationCode INT= 0; 
		   
             ReGenerateCode:
             SET @RandTwoFactorAutheticationCode = CAST((RAND() * (899999) + 100000) AS INT); --CAST(RAND()*1000000 as INT)

             IF LEN(@RandTwoFactorAutheticationCode) = 3
                 BEGIN
                     SET @RandTwoFactorAutheticationCode = '750'+@RandTwoFactorAutheticationCode;
                 END;
             ELSE
             IF LEN(@RandTwoFactorAutheticationCode) = 4
                 BEGIN
                     SET @RandTwoFactorAutheticationCode = '90'+@RandTwoFactorAutheticationCode;
                 END;
             ELSE
             IF LEN(@RandTwoFactorAutheticationCode) = 5
                 BEGIN
                     SET @RandTwoFactorAutheticationCode = '0'+@RandTwoFactorAutheticationCode;
                 END;
             ELSE
             IF LEN(@RandTwoFactorAutheticationCode) < 3
                 BEGIN
                     GOTO ReGenerateCode;
                 END;;;
           
		 
             
		   IF EXISTS (Select 1 from CandidateTwoFactorAuthentication Where CandidateID = @CandidateID)
			 BEGIN
			 Update CandidateTwoFactorAuthentication
			  Set Code =@RandTwoFactorAutheticationCode,
			  DateGeneratedUtc = GETUTCDATE()
			  Where CandidateID = @CandidateID
			 END
             
            SELECT @RandTwoFactorAutheticationCode 
             
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

