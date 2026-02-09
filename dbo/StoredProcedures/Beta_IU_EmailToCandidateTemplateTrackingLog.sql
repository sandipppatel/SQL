  
CREATE PROCEDURE [dbo].[Beta_IU_EmailToCandidateTemplateTrackingLog]          
-- =============================================          
-- Author      : Sandip Patel          
-- Create date : 18/Sep/2024          
-- Description : Insert sent Email To Candidate, Tracking Log should be stored to database.          
-- Parameters  : EXEC [Beta_IU_EmailToCandidateTemplateTrackingLog]    
-- =============================================     
--CAHNGE History   
--Sr.No         Name               Date               Reason                            Change   
--1      Sunil Jadhav        25 oct 2024         Fk Issue for                       Added check befor Insert   
--                                               EmailToCandidateTemplateTxnID   
-- =============================================   
--DECLARE  
 @RequirementID [int] = NULL,          
 @CandidateID [int]   = NULL,          
 @EmailToCandidateTemplateTxnID INT = NULL,          
 @ClickActionName VARCHAR(500) = NULL      
AS          
     BEGIN          
         BEGIN TRY          
             SET NOCOUNT ON;          
    DECLARE @ID INT = 0     
	IF Exists (SELECT 1 FROM CandidateMaster WITH (NOLOCK) WHERE CandidateID =@CandidateID)
	BEGIN
  IF EXISTS (SELECT 1 FROM EmailToCandidateTemplateTxn WITH (NOLOCK) WHERE EmailToCandidateTemplateTxnID=@EmailToCandidateTemplateTxnID )            
   BEGIN  
   INSERT INTO [dbo].EmailToCandidateTemplateTracking(          
   RequirementID ,          
   CandidateID ,          
   EmailToCandidateTemplateTxnID ,          
   ClickActionName ,          
   CreatedBy ,          
   CreatedDate )          
   VALUES          
    (@RequirementID ,          
     @CandidateID ,          
     @EmailToCandidateTemplateTxnID ,          
     @ClickActionName ,          
     55,   
  GETDATE()  
 )    
   END   
     
    SET @ID = IDENT_CURRENT('EmailToCandidateTemplateTracking');          
    SELECT @ID as EmailToCandidateTemplateTrackingID         
  END 
             SET NOCOUNT OFF;          
         END TRY          
         BEGIN CATCH          
             EXEC dbo.uspErrorHandling;          
         END CATCH;          
     END;

GO

