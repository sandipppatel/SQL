  
CREATE PROCEDURE [dbo].[Beta_usp_IU_CandidateeShieldScreeningAuthorization]  
-- =============================================  
-- Author:  nikita  
-- Create date: 28-12-2015  
-- Description:Insert EmailReceiveFromSvc Attachment   
--  Parameters : Exec usp_Service_InsertEmailReceiveFromSvcAttachment   
-- =============================================  
 -- Add the parameters for the stored procedure here    
 @CandidateID int =0  
 ,@SelectionID INT=0  
 ,@Name varchar(50)= NULL  
 ,@PrintedFullName varchar(100)= NULL  
 ,@CurrentEmployeeContact varchar(100)= NULL  
 ,@CurrentEmployeeNotContact varchar(100)= NULL  
 ,@SummaryRight varchar(200)= NULL  
 ,@Email varchar(255)= NULL  
 ,@EmailInitial varchar(255) =NULL  
 ,@MailingAddress varchar(255)= NULL  
 ,@SSN varchar(255) = NULL  
 ,@DOB datetime = NULL  
 ,@LicenseNo varchar(255) =NULL  
 ,@StateIssuer varchar(100)= NULL  
 ,@CompanyID int = 0  
 ,@Acknowledged varchar(500) =NULL  
 ,@FileName VARCHAR(300) = NULL  
 ,@FileContent VARBINARY(MAX) = NULL  
 ,@DocumentExtension VARCHAR(10) = NULL  
 ,@DocumentType VARCHAR(255) = NULL  
 ,@PrimarySignature VARCHAR(MAx) = NULL  
 ,@SecondarySignature  VARCHAR(MAX) = NULL  
AS  
BEGIN  
 BEGIN TRY  
 -- SET NOCOUNT ON added to prevent extra result sets from  
  SET NOCOUNT ON;  
  
  IF(@CandidateID>0 AND @SelectionID>0)  
   BEGIN  
    IF NOT EXISTS(SELECT 1 FROM CandidateeShieldScreeningAuthorization WITH(NOLOCK) WHERE CandidateID=@CandidateID AND SelectionID=@SelectionID)  
     BEGIN  
      INSERT INTO dbo.CandidateeShieldScreeningAuthorization  
      (   
      CandidateID  
      ,SelectionID  
      ,Name  
      ,PrintedFullName  
      ,CurrentEmployeeContact  
      ,CurrentEmployeeNotContact  
      ,SummaryRight  
      ,Email  
      ,EmailInitial  
      ,MailingAddress  
      ,SSN  
      ,DOB  
      ,LicenseNo  
      ,StateIssuer  
      ,CompanyID  
      ,Acknowledged  
      ,FileName  
      ,FileContent  
      ,DocumentExtension  
      ,DocumentType  
      ,CreatedDate  
      ,PrimarySignature  
      ,SecondarySignature  
      )    
       VALUES   
       (              
       @CandidateID  
       ,@SelectionID  
       ,@Name  
       ,@PrintedFullName  
       ,@CurrentEmployeeContact  
       ,@CurrentEmployeeNotContact  
       ,@SummaryRight  
       ,@Email  
       ,@EmailInitial  
       ,@MailingAddress  
       ,@SSN  
       ,@DOB  
       ,@LicenseNo  
       ,@StateIssuer  
       ,@CompanyID  
       ,@Acknowledged  
       ,@FileName  
       ,@FileContent  
       ,@DocumentExtension  
       ,@DocumentType  
       ,GETDATE()  
       ,@PrimarySignature  
       ,@SecondarySignature  
       )       
     END  
    ELSE   
     BEGIN  
      UPDATE CandidateeShieldScreeningAuthorization   
      SET Name=@Name  
      ,PrintedFullName=@PrintedFullName  
      ,CurrentEmployeeContact=@CurrentEmployeeContact  
      ,CurrentEmployeeNotContact=@CurrentEmployeeNotContact  
      ,SummaryRight=@SummaryRight  
      ,Email=@Email  
      ,EmailInitial=@EmailInitial  
      ,MailingAddress=@MailingAddress  
      ,SSN=@SSN  
      ,DOB=@DOB  
      ,LicenseNo=@LicenseNo  
      ,StateIssuer=@StateIssuer       
      ,Acknowledged=@Acknowledged  
      ,FileName=@FileName  
      ,FileContent=@FileContent  
      ,DocumentExtension=@DocumentExtension  
      ,DocumentType=@DocumentType       
      ,PrimarySignature=@PrimarySignature  
      ,SecondarySignature=@SecondarySignature  
      WHERE CandidateID=@CandidateID  AND SelectionID=@SelectionID  
    END  
  
  
    --email to HR   
    DECLARE @EmailSentTypeID INT=0  
     ,@FromEmailID INT=1  
     ,@ID INT=0  
     ,@UserID INT=55  
     ,@EmailTo VARCHAR(255)  
     ,@EmailBody NVARCHAR(MAX)      
     ,@EmailSubject VARCHAR(500)  
     ,@RequirementID INT=0  
     ,@RequirementCode VARCHAR(150)=''  
     ,@CandidateName VARCHAR(150)=''  
      
    DECLARE @url VARCHAR(1000)=NULL  
      
    SELECT @url=KeyValue FROM AppConfig WHERE KeyText='TalentArbor.SiteURL' AND CompanyID=1  
    SELECT @EmailTo=KeyValue FROM AppConfig WHERE KeyText='RCI.Common.HR' AND CompanyID=1  
  
  
    SELECT @CandidateID=S.CandidateID  
     ,@RequirementID=S.RequirementID  
     ,@RequirementCode=RM.RequirementCode  
     ,@CandidateName=nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),'')   
    FROM Selection S WITH(NOLOCK)  
     INNER JOIN RequirementMaster RM WITH(NOLOCK)  
      ON RM.RequirementID=S.RequirementID  
     INNER JOIN CandidateMaster CM WITH(NOLOCK)  
      ON CM.CandidateID=S.CandidateID  
     WHERE S.SelectionID=@SelectionID  
  
    SELECT @EmailBody=ViewContent,@EmailSubject=ViewName  
    FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/backgroundauthorizationformComplete.cshtml'  
         
    IF @EmailSentTypeID=0  
     BEGIN  
      SET @EmailSentTypeID = NULL  
     END  
  
    SET @EmailBody = Replace(@EmailBody,'#jobUrl#',@url +'TalentManagement/Requirement/Details/'+rtrim(ltrim(str(@RequirementID))));  
    SET @EmailBody=REPLACE(@EmailBody,'#JobCode#',ISNULL(@RequirementCode,''))  
  
    SET @EmailBody = Replace(@EmailBody,'#CandidateUrl#',@url +'TalentManagement/Candidate/Details/'+rtrim(ltrim(str(@CandidateID))));      
    SET @EmailBody=REPLACE(@EmailBody,'#CandidateName#',ISNULL(@CandidateName,''))  
      
  
     INSERT INTO [dbo].[EmailToCandidate](   
        FromEmailID  
       ,EmailTo  
       ,EmailSubject  
       ,EmailBody  
       ,EmailSentDate  
       ,EmailSentTypeID  
       ,RequirementID  
       ,UserID  
       ,CompanyID  
       )    
     VALUES   
       (@FromEmailID   
      ,RTRIM(LTRIM(@EmailTo))  
      ,RTRIM(LTRIM(@EmailSubject))  
      ,RTRIM(LTRIM(@EmailBody))  
      ,GETDATE()  
      ,@EmailSentTypeID   
      ,(CASE WHEN @RequirementID=0 THEN NULL ELSE @RequirementID END)  
      ,@UserID  
      ,@CompanyID  
       )   
  
     SET  @ID =  IDENT_CURRENT('EmailToCandidate')   
    
    IF (@ID<>0 or @ID IS NOT NULL)  
     BEGIN   
      INSERT INTO [dbo].[EmailToCandidateAttachment](  
        EmailToCandidateID  
       ,AttachmentName  
       ,AttachedDocument  
       ,DocumentExtension  
       ,DocumentType  
       ,CreatedModifiedDate)    
      VALUES(@ID  
        ,@FileName  
        ,@FileContent  
        ,RTRIM(LTRIM(@DocumentExtension))  
        ,RTRIM(LTRIM(@DocumentType))  
        ,GETDATE()  
       )           
     END   
    EXEC Beta_usp_IU_Replica_EmailToCandidate @ID  
    --end of email to HR  
   END  
 END TRY         
  BEGIN CATCH  
    EXEC dbo.uspErrorHandling   
  END CATCH;  
END

GO

