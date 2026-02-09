  
  
CREATE PROCEDURE [Usp_SC_Get_VerifyEmailCode]     
-- =============================================    
-- Author:  Aravindhan     
-- Create date: May-07-2024   
-- Description: To verify email code    
-- EXEC command : Exec [Usp_SC_Get_VerifyEmailCode] 'hmuser@pros.com',971694    
-- =============================================    
-- Add the parameters for the stored procedure here    
    
--DECLARE    
@EmailTo   VARCHAR(250),    
@EmailCode   INT    
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
             IF EXISTS    
             (    
                 SELECT TOP 1 CandidateAppVerificationId    
                 FROM CandidateAppVerification CM WITH (NOLOCK)    
                 WHERE VerificationEmail = @EmailTo and EmailCode = @EmailCode  AND (datediff(minute, EntryDate,GETDATE()) >=0 AND datediff(minute,EntryDate,GETDATE()) <=5)    
             )    
                 BEGIN    
                     UPDATE CandidateAppVerification    
                       SET    
                           IsVerify = 1,    
                           VerificationDate = GETDATE()    
                     WHERE EmailCode = @EmailCode;    
    
                     SELECT *    
                     FROM dbo.UDF_SC_GetSPStatusAndMessage(1, 240);    
                     RETURN;    
                 END;    
    ELSE IF EXISTS    
             (    
                 SELECT TOP 1 CandidateAppVerificationId    
                 FROM CandidateAppVerification CM WITH (NOLOCK)    
                 WHERE VerificationEmail =@EmailTo and EmailCode <> @EmailCode     
     --AND EntryDate >= GETDATE()    
     --AND (EntryDate >= GETDATE() and datediff(minute, EntryDate,GETDATE()) > 0 AND datediff(minute,EntryDate,GETDATE()) <=5)    
             )    
    BEGIN    
      SELECT *    
                     FROM dbo.UDF_SC_GetSPStatusAndMessage(2, 430);    
      RETURN;    
    END    
     ELSE IF EXISTS    
             (    
                 SELECT TOP 1 CandidateAppVerificationId    
                 FROM CandidateAppVerification CM WITH (NOLOCK)    
                 WHERE VerificationEmail =@EmailTo and EmailCode = @EmailCode AND (datediff(minute, EntryDate,GETDATE()) >5)    
             )    
              BEGIN    
      SELECT *    
                     FROM dbo.UDF_SC_GetSPStatusAndMessage(2, 242);    
      RETURN;    
     END    
                 
             SET NOCOUNT OFF;    
         END TRY    
         BEGIN CATCH       
             EXEC uspErrorHandling;    
     SELECT *    
                     FROM dbo.UDF_SC_GetSPStatusAndMessage(2, 242);    
      RETURN;    
         END CATCH;    
     END;

GO

