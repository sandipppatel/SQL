

    
CREATE PROCEDURE[Usp_SC_JobSeeker_ChangePassword]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 22-11-2022  
-- Description: Update the change password  
-- EXEC Usp_SC_JobSeeker_ChangePassword 12140, 'Lw07wixrMQqbQ1ey5+9JbA==', 'Lw07wixrMQqbQ1ey5+9JbA=='  
-- =============================================  
@CandidateID AS INT = NULL,  
@PasswordHashEncoded NVARCHAR(4000) = NULL,  
@Salt AS VARBINARY(32) = NULL  
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY   
  IF EXISTS (SELECT TOP 1 CandidateID FROM CandidateMaster WITH(NOLOCK) WHERE CandidateID = @CandidateID)  
  BEGIN  
   Update CandidateMaster   
   SET PasswordHashEncoded = @PasswordHashEncoded  
    ,Salt = @Salt  
   WHERE CandidateID = @CandidateID;  
   SELECT @CandidateID;  
  END;  
  ELSE  
  SELECT 0;  
 END TRY  
 BEGIN CATCH      
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO

