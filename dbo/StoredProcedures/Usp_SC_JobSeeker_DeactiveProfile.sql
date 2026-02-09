

  
CREATE PROCEDURE [Usp_SC_JobSeeker_DeactiveProfile]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 26-11-2022  
-- Description: Deactive Jobseeker Profile  
-- =============================================  
@CandidateID AS INT = NULL,  
@Comment varchar(2000) = NULL,  
@CompanyID AS INT = NULL,  
@UserID AS INT = NULL  
AS  
BEGIN  
SET NOCOUNT ON;  
 BEGIN TRY    
  IF NOT EXISTS( SELECT 1 FROM CandidateFlag WITH(NOLOCK) WHERE CandidateID=@CandidateID AND FlagID=11)  
   BEGIN  
    INSERT INTO [dbo].[CandidateFlag]  
       ([CandidateID]  
       ,[FlagID]  
       ,[Comment]  
       ,[CompanyID]  
       ,[CreatedDate]  
       ,[UserID])  
    VALUES  
       (@CandidateID  
       ,11 -- Flag for deactive profile  
       ,@Comment  
       ,@CompanyID  
       ,GETDATE()  
       ,@UserID)   
   END  
 SELECT @CandidateID;  
  
 END TRY  
 BEGIN CATCH   
     EXEC uspErrorHandling;  
 END CATCH;  
SET NOCOUNT OFF;  
END

GO

