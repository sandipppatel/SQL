
    
CREATE PROCEDURE [Beta_Careers_Get_MarketingEmailByCandidateAndRequirement]    
-- =============================================    
-- Author  : Brajesh kumar  
-- Create date : 17-Sep-2024  
-- Description : Fetch marketing email by candidate and requirement     
-- Parameters : Exec [Beta_Careers_Get_MarketingEmailByCandidateAndRequirement] 2,3    
-- =============================================    
-- Add the parameters for the stored procedure here    
@RequirementID   INT    = 0,   
@CandidateID    INT     = 0 
AS    
     BEGIN    
         BEGIN TRY    
             SET NOCOUNT ON;    
  
    DECLARE @CandidateEmail varchar(250) = '';  
      
    SELECT top 1 @CandidateEmail = Email from CandidateMaster CM with(nolock) where candidateid=@CandidateID;  
  
    SELECT TOP 1 FromEmailID, EmailTo, EmailSubject, EmailBody, EmailSentDate, EmailSentTypeID, RequirementID, UserID  
    FROM [dbo].EmailToCandidate  WITH (NOLOCK)  
             WHERE EmailSentTypeID = 2 AND RequirementID = @RequirementID AND EmailTo= @CandidateEmail  
             ORDER BY EmailSentDate DESC  
  
         END TRY    
         BEGIN CATCH    
    IF @@TRANCOUNT > 0     
    BEGIN    
    ROLLBACK TRANSACTION    
    END    
             EXEC dbo.uspErrorHandling;    
         END CATCH;    
     END;

GO

