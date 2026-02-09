CREATE PROCEDURE [dbo].[Beta_usp_IU_CandidateCallConversationTxn]      
-- =============================================      
-- Author  : Haresh Kyada      
-- Create date : 29-10-2018      
-- Description : Insert/update CandidateCallConversationTxn       
-- Parameters :       
-- =============================================    
--Change History        
--Sr,No       Name               Date            Changes         
-- 1)         Shailesh Desai     21 July 2025    Changes for CallSummary take input 4000 character

-- Add the parameters for the stored procedure here        
@CandidateCallConversationTxnID INT=0      
,@CallConversationID INT=0      
,@RequirementID INT=0      
,@UserID INT=0      
,@ContactNumber VARCHAR(20)=NULL      
,@CandidateID INT=0      
,@CallConversationText VARCHAR(MAX)=NULL      
,@CallSummary VARCHAR(MAX)=NULL      
,@TemplateID INT=0      
,@OtherTemplateID INT=0      
,@OtherPhoneNumber VARCHAR(15)=NULL      
,@CompanyID TINYINT=0      
AS      
BEGIN      
 BEGIN TRY      
 -- SET NOCOUNT ON added to prevent extra result sets from       
 SET NOCOUNT ON;      
 DECLARE @ID int=0        
  --I/U FOR CallConversation       
  IF @TemplateID=69-- Other      
  BEGIN      
   SET @TemplateID=@OtherTemplateID      
  END      
  IF(@TemplateID<>0)      
  BEGIN      
   IF EXISTS (SELECT 1 FROM TemplateMaster WITH(NOLOCK) WHERE TemplateID=@TemplateID)--CHECK FOR FK      
    BEGIN      
     IF(@CallConversationID=0)      
      BEGIN      
       INSERT INTO [dbo].[CallConversation]      
         (      
          CallConversationText      
          ,CallSummary      
          ,TemplateID      
         ,CompanyID      
         )        
        VALUES      
         (      
          @CallConversationText      
         ,RTRIM(LTRIM(@CallSummary))      
         ,@TemplateID      
         ,@CompanyID      
         )       
       SET  @CallConversationID=IDENT_CURRENT('CallConversation')      
      END      
     ELSE       
      BEGIN      
       UPDATE  [dbo].[CallConversation]      
        SET CallConversationText=@CallConversationText      
          ,CallSummary=RTRIM(LTRIM(@CallSummary))      
          ,TemplateID =@TemplateID      
        WHERE CallConversationID=@CallConversationID AND CompanyID=@CompanyID      
       SET @ID=@CallConversationID       
      END      
    END      
  END      
      
  --I/U FOR CandidateCallConversationTxn      
  IF @ContactNumber IS NULL OR @ContactNumber=''      
  BEGIN      
   SET @ContactNumber=@OtherPhoneNumber      
  END      
  IF (@RequirementID = 0)    
  BEGIN    
 SET @RequirementID = null    
  END    
  IF (@CallConversationID<>0 AND @CandidateID<>0)-- AND @RequirementID<>0)--CHECK FOR FK        
   BEGIN      
    IF(NOT EXISTS (SELECT 1 FROM CandidateCallConversationTxn WITH(NOLOCK) WHERE CallConversationID=@CallConversationID))      
     BEGIN      
      INSERT INTO [dbo].[CandidateCallConversationTxn]      
       (              
         CallConversationID      
        ,CandidateID      
        ,RequirementID      
        ,UserID      
        ,CandidateCallConversationDate      
        ,ContactNumber      
        ,CompanyID      
       )      
       VALUES      
       (      
         @CallConversationID      
        ,@CandidateID      
        ,@RequirementID      
        ,@UserID      
        ,GETDATE()      
        ,@ContactNumber      
        ,@CompanyID      
       )      
      SET @ID=IDENT_CURRENT('CandidateCallConversationTxn')      
     END      
    ELSE      
     BEGIN      
      UPDATE  [dbo].[CandidateCallConversationTxn]      
        SET CandidateID=@CandidateID      
         ,RequirementID=@RequirementID      
         ,UserID=@UserID               
         ,ContactNumber=@ContactNumber      
       WHERE CallConversationID=@CallConversationID AND CompanyID=@CompanyID      
      SET @ID=@CandidateCallConversationTxnID             
     END      
   END      
       
       
 --I/U other Phone number-CandidateMaster      
 IF(@OtherPhoneNumber<>'' AND @OtherPhoneNumber IS NOT NULL)      
 BEGIN      
  Declare @Mobile varchar(20)=null      
  Declare @Home varchar(20)=null      
  Declare @Work varchar(20)=null      
      
      
  SELECT @Mobile=Mobile      
   ,@Home=Home      
 ,@Work=Work      
   FROM CandidateMaster WHERE CandidateID=@CandidateID AND CompanyID=@CompanyID      
      
  IF @Mobile IS NULL OR @Mobile=''      
   BEGIN      
    UPDATE CandidateMaster SET Mobile=REPLACE(@OtherPhoneNumber,'-','')       
     WHERE CandidateID=@CandidateID AND CompanyID=@CompanyID      
   END      
  ELSE IF @HOME IS NULL OR @Home=''      
   BEGIN      
    UPDATE CandidateMaster SET Home=REPLACE(@OtherPhoneNumber,'-','')       
     WHERE CandidateID=@CandidateID AND CompanyID=@CompanyID      
   END      
  ELSE IF @Work IS NULL OR @Work=''      
   BEGIN      
    UPDATE CandidateMaster SET Work=REPLACE(@OtherPhoneNumber,'-','')       
     WHERE CandidateID=@CandidateID AND CompanyID=@CompanyID      
   END      
 END      
       
       
       
 Select @ID      
 END TRY             
    BEGIN CATCH      
    EXEC dbo.uspErrorHandling       
  END CATCH;      
END

GO

