CREATE PROCEDURE [DBO].[Usp_SC_IU_CandidatePassword]  
-- =============================================  
-- Author  : Nikita  
-- Create date : 29-03-2016  
-- Description : update Candidate master password  
-- Parameters :EXEC usp_IU_CandidatePassword 1,N'VS3IP8UHpKJxz0Yw4fVfAw=='  
-- Updated By : Vaibhavi Raval (11-20-2018) - If user register for both TSC and SourceAbled, then set password for both for first time  
/*  
History  
---  
Author  Date   Description  
Suchit  21-11-2022  Un used code remove and SP password update code added  
Suchit  08-03-2023  Security Enhancement  
Sandip  01-13-2026  Update logic has been modified. Previously, the condition was applied directly 
                    on the CandidateID field. Now, the process first retrieves the EmailID based on the given CandidateID, 
                    and the update is applied using the EmailID.
 
*/  
-- =============================================   
@CandidateID INT = 0,  
@PasswordHashEncoded NVARCHAR(4000) = NULL,  
@Salt AS VARBINARY(32) = NULL,  
@TalentChannelId AS INT = NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON;  
  DECLARE @ID INT = 0  
      ,@Pwd VARCHAR(100) = NULL  
      ,@Email VARCHAR(255) = NULL;  


    
  IF (@CandidateID <> 0  
   AND @CandidateID IS NOT NULL  
   AND @PasswordHashEncoded IS NOT NULL  
   AND @Salt IS NOT NULL)  
  BEGIN 
  SET @Email = (select Email from CandidateMaster CM WITH (NOLOCK) Where CM.CandidateID = @CandidateID)

    
   IF (@Email IS NOT NULL )  
   BEGIN  
    UPDATE [dbo].[CandidateMaster]  
    SET PasswordHashEncoded = @PasswordHashEncoded  
       ,Salt = @Salt  
    WHERE Email =  @Email;

    SET @ID = @CandidateID;  
   END;  
 
  END;  
  
  
  SELECT @ID;  
 END TRY  
 BEGIN CATCH  
  EXEC dbo.uspErrorHandling;  
 END CATCH;  
END;

GO

