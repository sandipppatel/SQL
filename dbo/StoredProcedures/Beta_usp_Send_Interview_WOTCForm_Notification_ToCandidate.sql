CREATE PROCEDURE [dbo].[Beta_usp_Send_Interview_WOTCForm_Notification_ToCandidate]   
/*--------------------------------------------------------------------------  
Author  : SWETA RANA  
Created On : 31 Jul 2023  
Description : EmailTemplate for WOTC Form  
  
  
EXEC Beta_usp_Get_Interview_WOTCForm_Notification_ToCandidate 10943855,2374,1,1,0  
*/  
/*  
Update History :-  
----------------------------------------------------------------------------------------------------  
SrNo. UpdatedDate  UpdatedBy        Description  
1.    08-Aug-2023   Sweta Rana      Added Entry to Wotc Txn table( EmailForWotcTxn) to check that email is sent only once to the candidate  
2.    24-Oct-2025   Sandip Patel.   Stop to sent an email to anyone as per Lee Corless mailed "Action Required: Complete WOTC Form ". this is handle by ADP since 2023.
*/  
  
@SelectionID INT = 0   
,@UserID INT=0  
,@ClientAccountTypeID INT=0  
,@CompanyID TINYINT=0   
,@InterviewDetailID INT=NULL  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON  
  
  DECLARE @EmailBody NVARCHAR(max)=NULL  
  DECLARE @EmailSubject VARCHAR(200)=NULL  
  DECLARE @FromEmailID INT=0  
  DECLARE @Ext VARCHAR(5)=NULL  
  DECLARE @CurrentUserEmail VARCHAR(255)=NULL  
  DECLARE @CurrentUserName VARCHAR(50)=''  
  DECLARE @LoginUserEmail VARCHAR(50)=''  
  DECLARE @UserCellNo VARCHAR(20)=NULL  
  DECLARE @InteviewDetailsID INT=NULL  
  DECLARE @UserWorkPhone VARCHAR(20)=NULL  
  DECLARE @EmailWotctxnID INT=0  
  
--Signature  
IF OBJECT_ID('tempdb..#UserTemp') IS NOT NULL  
   BEGIN  
    DROP TABLE #UserTemp;  
            END;  
  
  CREATE TABLE #UserTemp  
  (     
   Extension VARCHAR(5),  
   FromEmailID INT,  
   CurrentUserEmail VARCHAR(255),  
   CurrentUserName VARCHAR(50),  
   LoginUserEmail VARCHAR(50),  
   UserCellNo VARCHAR(20),  
   UserWorkPhone VARCHAR(20),  
  )  
     
  INSERT INTO #UserTemp EXEC Beta_usp_Get_UserSignatureByUserID @UserID, @CompanyID, @ClientAccountTypeID   
  SELECT   
   @Ext=Extension  
   ,@FromEmailID=FromEmailID  
   ,@CurrentUserEmail=CurrentUserEmail  
   ,@CurrentUserName=CurrentUserName   
   ,@LoginUserEmail=LoginUserEmail  
   ,@UserCellNo=UserCellNo  
   ,@UserWorkPhone=UserWorkPhone  
   FROM #UserTemp  
  
   --Candidate Details  
  DECLARE @CandidateName VARCHAR(150)=NULL  
  DECLARE @CandidateEmail VARCHAR(255)=NULL  
  DECLARE @RequirementID int=0  
  DECLARE @CandidateID INT=0   
  DECLARE @InterveiewID INT=0  
  SELECT  @CandidateID=s.CandidateID  
   ,@CandidateName=ISNULL(FirstName, ISNULL(LastName,' '))  
   ,@RequirementID=RM.RequirementID  
   ,@CandidateEmail=cm.Email  
   ,@InterveiewID=IM.InterviewID  
  
  FROM [dbo].InterviewMaster IM WITH (NOLOCK)  
  INNER JOIN InterviewTXN iTxn  WITH (NOLOCK) ON iTxn.InterviewID=im.InterviewID  
  INNER JOIN MultipleSelection MS  WITH (NOLOCK) ON MS.MultipleSelectionID=iTxn.MultipleSelectionID  
  INNER JOIN Selection S  WITH (NOLOCK) ON S.SelectionID=MS.SelectionID  
  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID=S.CandidateID  
  INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID  
  INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID   
  WHERE s.SelectionID=@SelectionID     
  AND S.CompanyID=@CompanyID  
   
  --Email Details  
  DECLARE @ATTACH Beta_AttachmentType  
  INSERT INTO @ATTACH   
  Select Top 1 FileName as AttachmentName,FileDocument as AttachedDocument,FileExtension as DocumentExtension,FileType as DocumentType  
  FROM ClientGeneralDocument  
  where DocumentType=7  
  
  SET @EmailSubject='Action Required: Complete WOTC Form'  
  SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/WOTCForm.cshtml' AND CompanyID=@CompanyID  
  IF(@EmailBody IS NOT NULL )  
   BEGIN  
    SET @EmailBody=REPLACE(@EmailBody,'#Candidate#',ISNULL(@CandidateName,''))  
    SET @EmailBody=REPLACE(@EmailBody,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))  
    SET @EmailBody=REPLACE(@EmailBody,'#UserEmail#',ISNULL(@CurrentUserEmail,''))  
    SET @EmailBody=REPLACE(@EmailBody,'#UserName#',ISNULL(@CurrentUserName,''))  
    SET @EmailBody=REPLACE(@EmailBody,'#UserDirectPhone#', CASE WHEN @UserWorkPhone IS NOT NULL AND @UserWorkPhone!='908-704-8843' THEN '<b>Direct Phone : </b>'+@UserWorkPhone ELSE '' END)  
   END  
  
   SELECT @EmailWotctxnID=EmailWotctxnID FROM EmailForWotcTxn WHERE RequirementID=@RequirementID AND CandidateID=@CandidateID  
  
   IF(@EmailWotctxnID = 0)  
   BEGIN  
   --Insert EmailToCandidate  
    --EXEC [dbo].[Beta_usp_IU_EmailToCandidate]  
    --                              @FromEmailID = @FromEmailID,  
    --                              @EmailTo = @CandidateEmail,  
    --                              @EmailSubject = @EmailSubject,  
    --                              @EmailBody = @EmailBody,  
    --                              @EmailSentTypeID = 3,  
    --                              @CandidateID = @CandidateID,  
    --                              @RequirementID = @RequirementID,  
    --                              @UserID = @UserID,  
    --                              @EmailReceiveFromSvcID = 0,  
    --                              @EmailStatusID = 0,  
    --                              @IsInstantMail = 0,  
    --      @ATTACH=@ATTACH,  
    --                              @CompanyID = @CompanyID;  
  
   --Insert value in Txn table  
     INSERT INTO [dbo].[EmailForWotcTxn]  
        ([InterviewID]  
        ,[CandidateID]  
        ,[RequirementID]  
        ,[CreatedDate]  
        ,[CreatedBy])  
        Values(@InterveiewID,  
        @CandidateID,  
        @RequirementID,  
        GETDATE(),  
        @UserID  
        )  
  
   END  
      
  
  
  
  
SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

