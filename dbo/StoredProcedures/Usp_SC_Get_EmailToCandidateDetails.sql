

CREATE PROCEDURE[Usp_SC_Get_EmailToCandidateDetails]    
-- =======================================================    
-- Author  : Vishakha Thorave    
-- Create date : 06 December 2023    
-- Description : Get EmailToCandidate Details    
-- exec Usp_SC_Get_EmailToCandidateDetails  31824  
-- =======================================================    
 -- Add the parameters for the stored procedure here  
@EmailToCandidateId INT = 0  
  
AS    
BEGIN     
 BEGIN TRY    
       SET NOCOUNT ON;    
      
        Select   
        EmailSubject,  
     EmailBody   
        from EmailToCandidate WITH(NOLOCK)  
     where EmailToCandidateID = @EmailToCandidateId  
   END TRY    
  BEGIN CATCH       
   EXEC uspErrorHandling;    
  END CATCH;    
END

GO

