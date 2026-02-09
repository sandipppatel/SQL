CREATE PROCEDURE [Beta_usp_Get_AuthorizationEmail_Notification_ToCandidate]          
--Author  : Haresh Kyada          
--Updated On : 02/25/2019          
--Description : Contract Termination Letter..           
--Parameters : Exec [Beta_usp_Get_AuthorizationEmail_Notification_ToCandidate]  11434670,1081,1,1        
--S.NO  Name    Date    Desc      
-- 1  Srishti Gaur  3-Oct-2024   Added a key 'Rangam.Career.WebsiteURL'      
-- SA releated url updated  
(          
@SelectionID INT = NULL          
,@UserID INT=0          
,@ClientAccountTypeID INT=0          
,@CompanyID TINYINT = NULL          
)          
AS          
BEGIN          
 BEGIN TRY          
  SET NOCOUNT ON     
  DECLARE @ParentCompanyID INT=1  
    
          SELECT @ParentCompanyID=KeyValue  FROM AppConfig WITH(NOLOCK)          
  WHERE KeyText='RCI.ParentCompany'   
  DECLARE @EmailBody VARCHAR(max)=NULL          
  DECLARE @Subject VARCHAR(500)=NULL          
          
  DECLARE @Emailcc VARCHAR(500)=NULL          
  --SELECT @Emailcc=keyValue FROM AppConfig (NOLOCK) WHERE KeyText='RCI.Common.HR'          
  --AND CompanyID=@CompanyID          
          
  DECLARE @EmailSubject VARCHAR(500) = NULL          
  DECLARE @SendEmail VARCHAR(255) = NULL          
  DECLARE @SendCandidateIDs INT = 0          
  DECLARE @RemainingSendEmail VARCHAR(255) = NULL          
  DECLARE @RemainingCandidateIDs INT = 0          
          
  DECLARE @ClientName VARCHAR(255) = NULL          
  DECLARE @EndDate VARCHAR(20);            
  DECLARE @CandidateName VARCHAR(255) = NULL          
            
  DECLARE @CandidateID INT=0          
  DECLARE @FromEmailID INT=0          
  DECLARE @Ext VARCHAR(5)=NULL          
  DECLARE @CurrentUserEmail VARCHAR(255)=NULL          
  DECLARE @CurrentUserName VARCHAR(50)=''          
  DECLARE @LoginUserEmail VARCHAR(50)=''          
  DECLARE @UserCellNo VARCHAR(20)=NULL          
  DECLARE @UserWorkPhone VARCHAR(20)=NULL          
            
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
          
  --CHECK IF EMAIL IS ALREADY SENT OR NOT           
  --Get Email Body text          
          
    SELECT @Subject=ViewName,@EmailBody=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/backgroundauthorizationform.cshtml'          
    AND CompanyID=@CompanyID                    
       
          
          
  SELECT @ClientAccountTypeID=client.ClientAccountTypeID          
  ,@SelectionID=S.SelectionID           
  ,@CandidateName=dbo.fnConvert_TitleCase(nullif(CONCAT(FirstName,' ',NULLIF(CONCAT(LastName,' '),' ')),''))           
  ,@CandidateID=S.CandidateID          
  FROM Selection S WITH(NOLOCK)          
   INNER JOIN CandidateMaster cm WITH(NOLOCK)           
    ON cm.CandidateID=s.CandidateID          
   inner join RequirementMaster RM WITH(NOLOCK)          
    on RM.requirementID=S.RequirementID          
   inner join ClientMaster client with(nolock)          
    on client.ClientID=rm.ClientID          
   INNER JOIN MultipleSelection MS WITH(NOLOCK)          
    ON MS.SelectionID=S.SelectionID AND MS.ActionTaken in(6,7)          
        
   WHERE S.SelectionID= @SelectionID AND S.CompanyID=@CompanyID          
            
  IF(@EmailBody IS NOT NULL)          
   BEGIN          
          
   DECLARE @SiteUrl VARCHAR(500)=NULL,@OldMethod VARCHAR(10)=NULL          
   DECLARE @qs VARCHAR(500)=NULL,@encoded VARCHAR(500)=NULL          
   SET @qs='CompanyID='+ LTRIM(RTRIM(STR(@CompanyID)))          
   SET @qs= @qs + '&sID='+ LTRIM(RTRIM(STR(@SelectionID)))          
   SET @qs = @qs + '&cID=' +LTRIM(RTRIM(STR(@CandidateID)))          
            
              
  --SET @qs = @qs + '&vID=' + ltrim(rtrim(str(3)));          
          
  SELECT @SiteUrl=KeyValue  FROM AppConfig WITH(NOLOCK)          
  WHERE KeyText='SiteURL.CRA.Rangam' AND CompanyID=@ParentCompanyID          
          
  --SELECT @encoded=dbo.UrlEncode([dbo].[Encrypt](@qs,'rangam','sarkar', 'SHA1', 2,'OFRna73m*aze01xY',256))          
  --SELECT @encoded=[dbo].[AESEncrypt](@qs)          
  SELECT @encoded=dbo.UrlEncode([dbo].[AESEncrypt](@qs))            
  SET @SiteUrl=@SiteUrl+'BackGroundCheck/Index?sp='+@encoded                     
          
  SELECT  @RemainingSendEmail = CM.Email          
    ,@RemainingCandidateIDs = s.CandidateID          
    ,@CandidateName=ISNULL(Cm.FirstName,cm.LastName)              
  FROM Selection S WITH(NOLOCK)          
   INNER JOIN CandidateMaster CM WITH(NOLOCK)           
    ON CM.CandidateID=S.CandidateID          
   INNER JOIN RequirementMaster RM WITH(NOLOCK)           
    ON RM.RequirementID=S.RequirementID          
   INNER JOIN ClientMaster Client WITH(NOLOCK)           
    ON Client.ClientID=RM.ClientID          
          
    INNER JOIN MultipleSelection MS WITH(NOLOCK)          
    ON MS.SelectionID=S.SelectionID AND MS.ActionTaken in(6,7)          
   WHERE S.SelectionID=@SelectionID AND S.CompanyID=@CompanyID          
            
            
   SET @EmailSubject= @Subject          
   SET @EmailBody=REPLACE(@EmailBody,'#AuthorizationUrl#',ISNULL(@SiteUrl,''))          
   SET @EmailBody=REPLACE(@EmailBody,'#CandidateName#',ISNULL(@CandidateName,''))          
   SET @EmailBody=REPLACE(@EmailBody,'#ExtNo#','Ext:'+ ISNULL(@Ext,''))          
   SET @EmailBody=REPLACE(@EmailBody,'#UserEmail#',ISNULL(@CurrentUserEmail,''))          
   SET @EmailBody=REPLACE(@EmailBody,'#UserName#',ISNULL(@CurrentUserName,''))          
   SET @EmailBody=REPLACE(@EmailBody,'#UserDirectPhone#',CASE WHEN @UserWorkPhone IS NOT NULL AND  @UserWorkPhone<>'908-704-8843' THEN '<b>Direct Phone :</b>'+@UserWorkPhone ELSE '' END)          
              
  SELECT           
   EmailBody =@EmailBody          
            ,EmailSubject = @EmailSubject          
            ,FromEmail = @CurrentUserEmail          
            ,FromEmailID = @FromEmailID          
            ,EmailSentTypeID = 1 -- contract type email to candidate          
   ,EmailTo=@RemainingSendEmail          
            ,RemainingSendEmail=@RemainingSendEmail          
   ,RemainingCandidateIDs=@RemainingCandidateIDs          
   ,SendCandidateEmail=@SendEmail          
   ,SendCandidateIDs=@SendCandidateIDs           
   ,s.CandidateID          
   ,RM.ClientID          
   ,RM.RequirementID          
   ,RM.RequirementCode          
   ,RM.ClientID          
   ,BCCTo=NULL          
   ,CCTo=ISNULL(@Emailcc,'')--+';'+ISNULL(TL.TeamLeadEmail,'')          
             
   FROM Selection S  WITH (NOLOCK)          
   INNER JOIN RequirementMaster rm WITH(NOLOCK) ON S.RequirementID=rm.RequirementID          
   INNER JOIN ClientMaster CM WITH(NOLOCK) ON CM.ClientID=rm.ClientID           
   WHERE S.SelectionID = @SelectionID AND S.CompanyID=@CompanyID          
  END          
 END TRY          
 BEGIN CATCH          
  EXEC uspErrorHandling          
 END CATCH;          
END

GO

