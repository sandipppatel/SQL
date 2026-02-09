
 CREATE PROCEDURE[Usp_SC_IU_CandidateNoResponce]   
-- =============================================  
-- Author:  Jaimn Patel  
-- Create date: 09/12/2024  
-- Description: To save No responce for the candidateID  
-- EXEC Usp_SC_IU_CandidateNoResponce 0,0
-- =============================================  
@CandidateID INT = 0,  
@UserID   INT = 0  
AS  
BEGIN  
 -- SET NOCOUNT ON added to prevent extra result sets from  
 -- interfering with SELECT statements.  
 SET NOCOUNT ON;  
  
  BEGIN TRY  
  IF (@CandidateID <> 0)  
  BEGIN  
   UPDATE [dbo].[CandidateIntakeTxn]  
      SET [ModifiedBy] = @UserID  
      ,[ModifiedDate] = GETDATE()  
      ,[NoResponse] = 1  
      ,[NoResponseBy] = @UserID  
      ,[NoResponseDate] = GETDATE()  
    WHERE CandidateID = @CandidateID  
  
  END  
    
  END TRY  
    BEGIN CATCH  
  IF(@@ERROR <> 0)  
   EXEC uspErrorHandling;  
    END CATCH;  
  
 SET NOCOUNT OFF;  
END

GO

