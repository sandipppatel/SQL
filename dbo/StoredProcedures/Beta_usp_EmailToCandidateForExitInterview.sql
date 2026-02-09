

CREATE PROCEDURE [dbo].[Beta_usp_EmailToCandidateForExitInterview]  
--=================================================================  
        --Author        :    Kruti Tur  
        --Created ON.    :   31/10/2023  
        --Parameter        : EXEC [Beta_usp_EmailToCandidateForExitInterview] @CompanyID=1,@CandidateID = 1242953,@TemplateID = 129, @UserID= 1920  
  --Description   : Cab - 9973 | sends email to candidate on initiate exit interview button on HR offered page.  
--=================================================================  
--DECLARE  
 @CompanyID TINYINT=0  
,@CandidateID INT = 0  
,@TemplateID INT = 125  
,@UserID int = 0  
,@EncryptedSelectionID varchar(255) = null  
,@CandidateIdstr varchar(255) = null  
  
AS  
BEGIN  
    BEGIN TRY  
        SET NOCOUNT ON  
  
    DECLARE @CandidateName NVARCHAR(50);  
    DECLARE @CurrentDate  NVARCHAR(50);  
    DECLARE @ClientName NVARCHAR(50);  
    DECLARE @RangamCaresName NVARCHAR(50);  
    DECLARE @EmailBody NVARCHAR(MAX)=NULL  
    DECLARE @EmailSubject VARCHAR(500) = NULL  
    DECLARE @EmailTo VARCHAR(255) = NULL  
 DECLARE @CompanyName varchar(255) = NULL  
    SET @CurrentDate = CONVERT(VARCHAR, GETDATE(), 105)   
SELECT   
   @ClientName = cm.ClientName,  
   @EmailTo = cmaster.Email,  
   @CandidateName = CONCAT(UPPER(LEFT(cmaster.FirstName,1))+LOWER(SUBSTRING(cmaster.FirstName,2,LEN(cmaster.FirstName))),' ',UPPER(LEFT(cmaster.LastName,1))+LOWER(SUBSTRING(cmaster.LastName,2,LEN(cmaster.LastName))))   
   FROM CandidateMaster cmaster WITH (NOLOCK)  
      LEFT JOIN ClientMaster cm WITH (NOLOCK) on cm.ClientID = cmaster.ClientID  
      WHERE cmaster.CandidateID = @CandidateID  
  -- SET @EmailSubject = 'Exit Interview Request'  
  
 DECLARE @url VARCHAR(1000)=NULL  
 DECLARE @RangamCareerUrl VARCHAR(500)= NULL;     
 DECLARE @SourceProsRightToRepresentUrl VARCHAR(500)= NULL;               
 SET @CompanyName = (SELECT CompanyName FROM Companymaster WITH(NOLOCK) WHERE CompanyID = @CompanyID)  
    SELECT @RangamCareerUrl=KeyValue FROM AppConfig WHERE KeyText='SiteURL.CRA.Rangam'  
 SELECT @SourceProsRightToRepresentUrl=KeyValue FROM AppConfig WHERE KeyText='SiteURL.CRA.Rangam' AND CompanyID = @CompanyID  
  
   DECLARE @HTML NVARCHAR (4000)       
   DECLARE @tableHTML nvarchar(max)  
   DECLARE @Table NVARCHAR(MAX) = ''   
  
--SELECT TOP  1 @EmailBody=  TemplateFile from TemplateMaster where TemplateID=129  
  
SELECT @EmailBody = ViewContent, @EmailSubject = ViewName  
  FROM ViewMaster WITH (NOLOCK)  
  WHERE ViewPath = '/Views/MailTemplate/ExitInterviewEmail.cshtml' AND CompanyID = @CompanyID;  
  
  
DECLARE @CandidateIDText varchar(255) = cast(@CandidateID as varchar(255))  
  
SET @EmailBody=REPLACE(@EmailBody,'#SurveyLink#', ISNULL((@SourceProsRightToRepresentUrl+'Survey/ExitInterviewSurvey?sp='+ @CandidateIdstr),''));  
--SET @EmailBody=REPLACE(@EmailBody,'#SurveyLink#', ISNULL(('Survey/ExitInterviewSurvey?candid='+ @CandidateIdstr),''));  
SET @EmailBody=REPLACE(@EmailBody,'#CompanyName#', ISNULL(@CompanyName,''));  
SET @EmailBody=REPLACE(@EmailBody,'#ScheduleTime#', ISNULL(@RangamCareerUrl+'CandidateCallRequest/ScheduleCallForExitInterview?selid='+@EncryptedSelectionID,''));  
SET @EmailBody=REPLACE(@EmailBody,'#CurrentDate#', ISNULL(@CurrentDate,''));  
SET @EmailBody=REPLACE(@EmailBody,'#CandidateName#', ISNULL(@CandidateName,''));  
SET @EmailBody=REPLACE(@EmailBody,'#RangamCaresName#', ISNULL(@RangamCaresName,''));  
SET @EmailBody=REPLACE(@EmailBody,'#ClientName#', ISNULL(@ClientName,''));  
  
  
        DECLARE @FromEmailID INT=0  
        DECLARE @EmailText NVARCHAR(255)=@EmailBody  
        DECLARE @CurrentUserEmail VARCHAR(255)=NULL  
        DECLARE @CurrentUserName VARCHAR(50)=''  
        DECLARE @ID INT=0  
  DECLARE @EmailToCC varchar(255) = NULL  
  
        SELECT   
            @FromEmailID=FM.FromEmailID,  
            @CurrentUserEmail=FM.Email,  
            @CurrentUserName=UM.DisplayUserName   
        FROM UserMaster UM WITH(NOLOCK)  
        INNER JOIN UserCompanyTxn uct WITH(NOLOCK) ON uct.UserID=um.UserID   
        INNER JOIN FromEmailMaster FM WITH(NOLOCK) ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1                      
        WHERE UM.UserID=@UserID AND UCT.CompanyID=@CompanyID  
  
      EXEC [dbo].[Beta_usp_IU_EmailToCandidate]  
       @FromEmailID = @FromEmailID,  
       @EmailTo = @EmailTo,  
       @CCTo = null,  
       @EmailSubject = @EmailSubject,  
       @EmailBody = @EmailBody,  
       @EmailSentTypeID = 1,  
       @CandidateID = @CandidateID,  
       @RequirementID = NULL,  
       @UserID = @UserID,  
       @EmailReceiveFromSvcID = NULL,  
       @EmailStatusID = NULL,  
       @IsInstantMail = 0,  
       @CompanyID = @CompanyID;  
       --@ATTACH = @Attachment;    
       SET @ID = IDENT_CURRENT('EmailToCandidate');  
                    SELECT @ID;      
  END TRY  
  
    BEGIN CATCH  
SELECT 0  
        EXEC uspErrorHandling   
    END CATCH;  
END

GO

