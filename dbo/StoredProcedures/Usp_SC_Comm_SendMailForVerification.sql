
CREATE PROCEDURE [Usp_SC_Comm_SendMailForVerification]
-- =============================================
-- Author		: Aravindhan
-- Create date	: 30-DEC-2022
-- Description	: Email send to community member for verification process 
-- EXEC command	: Exec [Usp_SC_Comm_SendMailForVerification] 'test@rangam.com'
-- Swt default insert value as 0 for ISVERIFY column on insertion by Aravindhan on 11-May-2023
-- =============================================
-- Add the parameters for the stored procedure here		
@CommunityMemberID   INT = 0
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from

             SET NOCOUNT ON;            
             DECLARE  			 
			   @RandomVerificationCode INT= 0; 
		   

             ReGenerateCode:
             SET @RandomVerificationCode = CAST((RAND() * (899999) + 100000) AS INT); --CAST(RAND()*1000000 as INT)

             IF LEN(@RandomVerificationCode) = 3
                 BEGIN
                     SET @RandomVerificationCode = '750'+@RandomVerificationCode;
                 END;
             ELSE
             IF LEN(@RandomVerificationCode) = 4
                 BEGIN
                     SET @RandomVerificationCode = '90'+@RandomVerificationCode;
                 END;
             ELSE
             IF LEN(@RandomVerificationCode) = 5
                 BEGIN
                     SET @RandomVerificationCode = '0'+@RandomVerificationCode;
                 END;
             ELSE
             IF LEN(@RandomVerificationCode) < 3
                 BEGIN
                     GOTO ReGenerateCode;
                 END;;;


             BEGIN TRAN;            
		 
             
		   IF EXISTS (Select 1 from CommunityAppVerification Where CommunityMemberID = @CommunityMemberID)
			 BEGIN
				DELETE  FROM CommunityAppVerification Where CommunityMemberID = @CommunityMemberID
			 END

			  INSERT INTO [dbo].[CommunityAppVerification]
			   ([EmailCode]
			   ,[CommunityMemberId]
			   ,[IsVerify]
			   ,[VerificationDate]
			   ,[EntryDate])
			   VALUES
			   (@RandomVerificationCode
			   ,@CommunityMemberID
			   ,0
			   ,null
			   ,GETDATE())
             
		 
             COMMIT TRAN;
             IF @@TRANCOUNT = 0
                 BEGIN
                     SELECT @RandomVerificationCode 
                 END;
         END TRY
         BEGIN CATCH
             IF @@TRANCOUNT > 0
                 BEGIN
                     SELECT 0
                 END;
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

