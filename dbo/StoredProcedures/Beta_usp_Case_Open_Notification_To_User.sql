CREATE PROCEDURE [Beta_usp_Case_Open_Notification_To_User]     
/*    
Author  : Haresh Kyada    
Created ON. : 20/03/2020    
Description : New Case Open Notofication    
--Change History       
--SR.No     Name    Date      Changes                 
--1   Vaibhavi Raval  11 Nov 2024        https://intranet.rangam.com/CabMaster/Edit?feedbackId=10763    
*/    
 @RequestID INT = 0    
,@OwnerShipID INT = 0    
,@StatusText VARCHAR(255) = NULL    
,@RequestName VARCHAR(255) = NULL    
,@PriorityText VARCHAR(255) = NULL    
,@RequestType VARCHAR(255) = NULL    
,@AssignedTo VARCHAR(MAX) = NULL    
,@Notes VARCHAR(MAX) = NULL    
,@CCEmail VARCHAR(MAX) = NULL    
AS    
    
BEGIN    
  BEGIN TRY    
    SET NOCOUNT ON    
        
 DECLARE @EmailTo VARCHAR(MAX)    
 ,@EmailCc VARCHAR(500)    
 ,@EmailText VARCHAR(MAX)    
 ,@UserName VARCHAR(50)    
 ,@SiteUrl VARCHAR(255)    
 ,@CompanyID INT=1    
  
 SET @Notes =  NULL; -- We do not need to send notes to emails - CAB #10763  
     
 IF len(@AssignedTo)>0    
  BEGIN    
   SELECT @EmailTo=STUFF(    
          (    
          SELECT ';'+CONVERT( VARCHAR(max), UserEmail)    
          from UserMaster WITH(NOLOCK) where userID IN (    
          select Data from dbo.Split(@AssignedTo,','))    
          FOR XML PATH('')    
          ), 1, 1, '')    
  END    
    SELECT @Emailcc=UserEmail    
          FROM UserMaster WITH(NOLOCK) where userID =@OwnerShipID    
              
    if(@Emailcc IS NULL)    
   BEGIN    
    SET @EmailCc=@CCEmail       
   END    
  ELSE    
   BEGIN    
    SET @EmailCc=@EmailCc +';' +ISNULL(@CCEmail,'')    
   END    
    
    SELECT @EmailText=ViewContent FROM ViewMaster WITH(NOLOCK) WHERE ViewPath='/Views/MailTemplate/CaseManagementOpen.cshtml'    
   AND CompanyID=@CompanyID    
    
       
   SELECT @SiteUrl=KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText='TalentArbor.SiteURL'    
   AND CompanyID=@CompanyID    
    
   SET  @SiteURL=@SiteUrl+'SupportTicket/Ticket/Index?rID='+ltrim(rtrim(str(@RequestID)))    
       
   SELECT @UserName=DisplayUserName FROM UserMaster WITH(NOLOCK) WHERE UserID=@OwnerShipID    
       
   SET @EmailText=REPLACE(@EmailText,'#CaseRequestUrl#',ISNULL(@SiteURL,''))    
   SET @EmailText=REPLACE(@EmailText,'#CaseID#',ISNULL(str(@RequestID),''))    
   SET @EmailText=REPLACE(@EmailText,'#RequestName#',ISNULL(@RequestName,''))    
   SET @EmailText=REPLACE(@EmailText,'#UserName#',ISNULL(@UserName,''))    
   SET @EmailText=REPLACE(@EmailText,'#CaseStatus#',isnull(@StatusText,''))    
   SET @EmailText=REPLACE(@EmailText,'#CaseType#',isnull(@RequestType,''))    
   SET @EmailText=REPLACE(@EmailText,'#Details#',ISNULL(@Notes,''))    
       
   DECLARE @SUB VARCHAR(250)    
   SET @SUB='SourcePros:: Case request is created  by '+@UserName+' - CASE ID :: #'+LTRIM(RTRIM(STR(@RequestID)))+'#'    
     DECLARE @EmailNotificationToUserID INT=0    
         
     EXEC Beta_usp_IU_EmailNotificationToUser     
      @EmailTo=@EmailTo,    
      @EmailBCC =NULL,    
      @EmailCC =@EmailCc,    
      @EmailSubject =@SUB,    
      @EmailBody =@EmailText,    
      @FromEmailID =1,    
      @SenderUserID=55,--default auto generated user due to not allowed NULL    
      @CompanyID=@CompanyID,    
      @ID = @EmailNotificationToUserID OUTPUT    
    
        
  select @EmailNotificationToUserID    
    
  END TRY    
  BEGIN CATCH    
    EXEC uspErrorHandling    
  END CATCH;    
END

GO

