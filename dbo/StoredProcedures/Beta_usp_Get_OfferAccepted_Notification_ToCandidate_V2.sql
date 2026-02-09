    
    
CREATE PROCEDURE [Beta_usp_Get_OfferAccepted_Notification_ToCandidate_V2]     
/*    
Author  : ravisha joshi    
Created On : 15 Jan 2024    
Description : Selection for Offer Accepted Schedule Notification Details...............    
Parameters : EXEC  [dbo].[Beta_usp_Get_OfferAccepted_Notification_ToCandidate] 10935986,1081,1,3,1    
    
--Update History :-    
------------------------------------------------------------------------------------------------------    
--SrNo.                        UpdatedDate                    UpdatedBy                     Description    
--1          16-July-2024       Shailesh Desai    CAB ID 10530    
--2          13-Sep-2024       Brijesh                CAB 10768  
*/    
@SelectionID INT = 0     
,@UserID INT=0    
,@MailType INT=0 --for Survey Email=1,offer=2,referral=3    
,@ClientAccountTypeID INT=0    
,@CompanyID TINYINT=0     
,@SurveyMasterID INT = NULL     
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON    
  --=====CHECK CHECK CRA FROM OLD SOURCE PROS OR NEW     
  DECLARE @CRAFromPage VARCHAR(5)    
  SELECT @CRAFromPage=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@CompanyID AND KeyText='CRA.FromPage'    
        
    
  DECLARE @SiteUrl VARCHAR(500)=NULL    
  DECLARE @ActionName VARCHAR(50)='Survey/question?sp=';    
  DECLARE @SurveyMemberTypeID INT    
    
  ---========== SET Right To Represent Url================================    
  IF (@CRAFromPage='false')    
   BEGIN    
    DECLARE @TalonAccount INT    
    SELECT @TalonAccount=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@CompanyID AND KeyText='Client.AccountType.Talon'    
    IF @ClientAccountTypeID=@TalonAccount    
     BEGIN    
      SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@CompanyID AND KeyText='SiteURL.CRA.Talon'       
     END    
    ELSE    
     BEGIN    
      SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE CompanyID=@CompanyID AND KeyText='SiteURL.CRA.Rangam'    
     END    
    
    IF(@SurveyMasterID IS NULL)    
    BEGIN    
     SELECT @SurveyMasterID = KeyValue from AppConfig WITH(NOLOCK) where KeyText = 'Survey.OfferAccepted' AND CompanyID = 1         
    END    
    SELECT @SurveyMemberTypeID = SurveyMemberTypeID  FROM SurveyMemberType WITH(NOLOCK) WHERE SurveyMemberTypeName = 'Candidate'    
    
    DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL    
        
    SET @qs='sID='+ LTRIM(RTRIM(STR(@SelectionID)))    
    SET @qs= @qs + '&smID='+ LTRIM(RTRIM(STR(@SurveyMasterID)))    
    SET @qs= @qs + '&mtID='+ LTRIM(RTRIM(STR(@SurveyMemberTypeID)))    
    SET @qs = @qs + '&uID=' +LTRIM(RTRIM(STR(@UserID)))    
    --SET @qs = @qs + '&aID=' +LTRIM(RTRIM(STR(7)))    
    --SET @qs = @qs + '&uID=' +LTRIM(RTRIM(STR(@UserID)))    
    --SELECT @encoded=dbo.UrlEncode([dbo].[Encrypt](@qs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))     
    --SELECT @encoded=[dbo].[AESEncrypt](@qs)     
    SELECT @encoded=dbo.UrlEncode([dbo].[AESEncrypt](@qs))     
    SET @SiteUrl=@SiteUrl+@ActionName+@encoded    
   END    
    
  DECLARE @EmailBody VARCHAR(max)=NULL    
  DECLARE @EmailSubject VARCHAR(200)=NULL    
  DECLARE @FromEmailID INT=0    
  DECLARE @Ext VARCHAR(5)=NULL    
  DECLARE @CurrentUserEmail VARCHAR(255)=NULL    
  DECLARE @CurrentUserName VARCHAR(50)=''    
  DECLARE @LoginUserEmail VARCHAR(50)=''    
  DECLARE @UserCellNo VARCHAR(20)=NULL    
  DECLARE @UserWorkPhone VARCHAR(20)=NULL    
  --SELECT @Ext=Extension,    
  -- @FromEmailID=FM.FromEmailID,    
  -- @CurrentUserEmail=FM.Email,    
  -- @CurrentUserName=UM.DisplayUserName     
  -- ,@LoginUserEmail=um.UserEmail    
  -- ,@UserCellNo=um.CellPhone    
  --FROM UserMaster UM WITH(NOLOCK)    
  --INNER JOIN UserCompanyTxn uct WITH(NOLOCK)    
  -- ON uct.UserID=um.UserID     
  --INNER JOIN FromEmailMaster FM WITH(NOLOCK)    
  -- ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1        
  -- WHERE UM.UserID=@UserID     
  -- AND uct.ClientAccountTypeID=@ClientAccountTypeID     
  -- AND uct.CompanyID=@CompanyID    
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
    
  DECLARE @CandidateName VARCHAR(150)=NULL    
  DECLARE @CandidateEmail VARCHAR(255)=NULL    
  DECLARE @RequirementID int=0    
  DECLARE @CandidateID INT=0     
  DECLARE @ClientID INT=0     
  DECLARE @TREmail Varchar(MAX)=NULL    
  DECLARE @AMEmail Varchar(MAX)=NULL    
  DECLARE @TLMEmail Varchar(MAX)=NULL    
  DECLARE @SDMEmail Varchar(MAX)=NULL    
  DECLARE @DSDEmail Varchar(255)=NULL    
  DECLARE @DFEmail Varchar(255)=NULL    
  DECLARE @url VARCHAR(1000)=NULL    
    
  SELECT @url=KeyValue from AppConfig WITH(NOLOCK) where KeyText='TalentArbor.SiteURL' AND CompanyID=1    
    
  SELECT  @CandidateID=s.CandidateID    
   ,@CandidateName=nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),'')     
   ,@CandidateEmail=cm.Email    
   ,@SelectionID=S.SelectionID    
   ,@RequirementID=RM.RequirementID    
   ,@AMEmail=AccountManager.UserEmail    
   ,@TLMEmail=TeamLead.UserEmail--Added By Sweta Rana On  bhavin's Request    
   ,@SDMEmail=SDM.UserEmail--Added By Sweta Rana On  bhavin's Request    
   ,@DSDEmail=DSD.UserEmail    
   ,@DFEmail=DF.UserEmail    
   ,@ClientID=CLM.ClientID       
    
  FROM Selection s WITH(NOLOCK)    
  INNER JOIN SingleSelection SS WITH(NOLOCK) ON SS.SelectionID=S.SelectionID    
  INNER JOIN MultipleSelection MS WITH(NOLOCK) ON MS.SelectionID=s.SelectionID    
  INNER JOIN OfferAcceptedTXN OAT WITH(NOLOCK) ON OAT.MultipleSelectionID=MS.MultipleSelectionID    
  INNER JOIN OfferAcceptedMaster OAM WITH(NOLOCK) ON OAm.OfferAcceptedID=OAT.OfferAcceptedID      
  INNER JOIN CandidateMaster CM WITH (NOLOCK) ON CM.CandidateID=S.CandidateID    
  INNER JOIN RequirementMaster  RM WITH (NOLOCK) ON RM.RequirementID=S.RequirementID    
  INNER JOIN ClientMaster CLM WITH (NOLOCK) ON CLM.ClientID = RM.ClientID     
  LEFT OUTER JOIN RequirementUserTxn RMUSER WITH(NOLOCK) ON RMUSER.RequirementID=rm.RequirementID    
  LEFT OUTER JOIN UserMaster TeamLead WITH(NOLOCK) ON RMUSER.TeamLead=TeamLead.UserID    
  LEFT OUTER JOIN UserMaster AccountManager WITH(NOLOCK) ON RMUSER.AccountManager=AccountManager.UserID    
  LEFT OUTER JOIN UserMaster SDM WITH(NOLOCK) ON RMUSER.SDMID=SDM.UserID      
  LEFT OUTER JOIN UserMaster DSD WITH(NOLOCK) ON RMUSER.DSDID=DSD.UserID    
  LEFT OUTER JOIN UserMaster DF WITH(NOLOCK) ON RMUSER.DirectorFulfillmentID=DF.UserID    
  WHERE s.SelectionID=@SelectionID       
  AND S.CompanyID=@CompanyID    
  --Added By Sweta Rana On  bhavin's Request    
   SET @TREmail =STUFF(    
                                          (    
                                              SELECT+';'+UM.UserEmail    
                                              FROM Selection S WITH(NOLOCK)     
            INNER JOIN CandidateMaster CM WITH(NOLOCK)    
             ON CM.CandidateID=S.CandidateID    
            INNER JOIN MultipleSelection MS WITH(NOLOCK)    
             ON MS.SelectionID=S.SelectionID and ms.ActionTaken=3    
             INNER JOIN UserMaster UM WITH (NOLOCK) ON MS.UserID=UM.UserID    
                                                   --INNER JOIN UserCompanyTxn UCT WITH (NOLOCK) ON UCT.UserID = UM.UserID     
                                                   --INNER JOIN FromEmailMaster FEM WITH (NOLOCK) ON fem.FromEmailID = Uct.FromEmailID    
               --AND FEM.ClientAccountTypeID = 1    
                                              WHERE um.IsActive = 1    
                                                     AND S.SelectionID=@SelectionID    
                                                   -- AND um.RoleID IN(8,35,36)    
                                              FOR XML PATH('')    
     ), 1, 1, '')    
    
  --Get Email Body text    
  IF @ClientAccountTypeID=2    
   BEGIN    
    IF @MailType=1     
     BEGIN    
      SET @EmailSubject='On-boarding Experience Survey'    
      SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/TalonOfferAcceptedSurvey.cshtml'    
       AND CompanyID=@CompanyID    
          
      IF (@CRAFromPage='false')    
       BEGIN    
        SET @EmailBody=REPLACE(@EmailBody,'#SubmissionSurveyUrl#',ISNULL(@SiteUrl,''))    
       END    
     END     
    ELSE     
     BEGIN    
      SET @EmailSubject='Interview Reminder '    
      SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/taloninterviewEmail.cshtml'    
       AND CompanyID=@CompanyID    
     END       
   END    
  ELSE     
   BEGIN    
    IF @MailType=1    
     BEGIN    
      SET @EmailSubject='On-boarding Experience Survey'    
      SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/OfferAcceptedSurvey.cshtml'    
       AND CompanyID=@CompanyID    
          
      IF (@CRAFromPage='false')    
       BEGIN    
        SET @EmailBody=REPLACE(@EmailBody,'#SubmissionSurveyUrl#',ISNULL(@SiteUrl,''))    
       END    
     END      
    ELSE     
     BEGIN    
      SET @EmailSubject='Interview Reminder '    
      SELECT @EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/interviewEmail.cshtml'    
       AND CompanyID=@CompanyID    
     END    
   END    
    
  IF(@EmailBody IS NOT NULL )    
   BEGIN    
    declare @reqCode varchar(50)    
    declare @EmailText varchar(max)    
    declare @CCTo varchar(max)    
    set @EmailText=@EmailBody    
    
    
   SET @CCTo = dbo.Beta_Udf_NormalizeEmailString(CONCAT(  
       ISNULL(@SDMEmail, ''), ';',  
       ISNULL(@TLMEmail, ''), ';',  
       ISNULL(@AMEmail, ''), ';',  
       ISNULL(@TREmail, ''), ';',  
       ISNULL(@DSDEmail, ''), ';',  
       ISNULL(@DFEmail, '')  
   ));  
        
    SET @EmailText=REPLACE(@EmailText,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))    
    SET @EmailText=REPLACE(@EmailText,'#UserEmail#',ISNULL(@CurrentUserEmail,''))    
    SET @EmailText=REPLACE(@EmailText,'#UserName#',ISNULL(@CurrentUserName,''))    
    --SET @EmailText=REPLACE(@EmailText,'#UserWorkPhone#',ISNULL(@UserWorkPhone,''))    
    SET @EmailText=REPLACE(@EmailText,'#UserDirectPhone#',CASE WHEN @UserWorkPhone IS NOT NULL AND @UserWorkPhone !='908-704-8843' THEN '<b>Direct Phone :</b>'+@UserWorkPhone ELSE '' END)    
    IF @MailType=1    
     BEGIN    
      IF(@ClientID=110) -- Send email to SDM,AM,TL,Recruiter do not make change for Inhouse consultants    
      BEGIN    
       SELECT CandidateID=@CandidateID    
       ,RequirementID=@RequirementID    
       ,EmailTo=@CandidateEmail    
       ,EmailSubject=@EmailSubject    
       ,EmailBody=@EmailText    
       ,BCCTo='error.sourcepros@rangam.com'    
       ,EmailSentTypeID=1 --general EMail to candidate    
       ,EmailForward=@CurrentUserEmail    
       ,FromEmailID=@FromEmailID    
     END    
     ELSE    
      BEGIN    
       SELECT CandidateID=@CandidateID    
       ,RequirementID=@RequirementID    
       ,EmailTo=@CandidateEmail    
       ,EmailSubject=@EmailSubject    
       ,EmailBody=@EmailText    
       ,CCTo=@CCTo ---Added By Sweta Rana On  bhavin's Request    
       ,BCCTo='error.sourcepros@rangam.com'    
       ,EmailSentTypeID=1 --general EMail to candidate    
       ,EmailForward=@CurrentUserEmail    
       ,FromEmailID=@FromEmailID    
      END    
        
    END      
   END    
  SET NOCOUNT OFF    
 END TRY        
 BEGIN CATCH    
  EXEC uspErrorHandling    
 END CATCH;    
END

GO

