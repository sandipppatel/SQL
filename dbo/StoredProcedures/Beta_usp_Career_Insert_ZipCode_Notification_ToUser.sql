CREATE PROCEDURE [Beta_usp_Career_Insert_ZipCode_Notification_ToUser]   
/*  
Author  : Shailesh Desai  
Created On : 16/09/2022  
Description : Insert_ZipCode_Notification_ToUser...............  
Parameters : EXEC  [dbo].[Beta_usp_Career_Insert_ZipCode_Notification_ToUser] 5413740,1081,1   
Comment  : Shailesh Desai -Changed the site url On 06 JAN 2023    

--Update History :-    
------------------------------------------------------------------------------------------------------    
--SrNo.                        UpdatedDate                    UpdatedBy                     Description    
--1								 03-Apr-2025					Srishti Gaur			 Replacing career site url to ta 
*/  
@CandidateID INT = 0  
,@CompanyID INT = 0  
,@UserID INT = 0  
,@ZipcodeID INT = 0  
  
AS  
BEGIN  
 BEGIN TRY  
  SET NOCOUNT ON  
  
  
  DECLARE @EmailBody VARCHAR(max)=NULL  
  
  DECLARE @FromEmailID INT=0  
  DECLARE @CountryCompanyID INT=0  
  DECLARE @Ext VARCHAR(5)=NULL  
  DECLARE @CurrentUserEmail VARCHAR(255)=NULL  
  DECLARE @CurrentUserName VARCHAR(50)=''  
  DECLARE @LoginUserEmail VARCHAR(50)=''  
  DECLARE @careersiteurl VARCHAR(250)=''  
  
  SELECT @Ext=Extension,  
   @FromEmailID=FM.FromEmailID,  
   @CurrentUserEmail=FM.Email,  
   @CurrentUserName=UM.DisplayUserName   
   ,@LoginUserEmail=um.UserEmail  
  FROM UserMaster UM WITH(NOLOCK)  
  INNER JOIN UserCompanyTxn uct WITH(NOLOCK)  
   ON uct.UserID=um.UserID   
  INNER JOIN FromEmailMaster FM WITH(NOLOCK)  
   ON uct.FromEmailID=FM.FromEmailID AND FM.IsActive=1       
  WHERE UM.UserID=@UserID   
   AND uct.ClientAccountTypeID=1  
   AND UM.CompanyID=1  
  
   SELECT @CountryCompanyID = CompanyID FROM dbo.CountryMaster WITH (NOLOCK) WHERE CountryID = @CompanyID  
  
   DECLARE @EmailToCandidateID INT= 0,      
    @SourceProsUrl varchar(500);  
   SELECT @SourceProsUrl=KeyValue from AppConfig WITH(NOLOCK) where CompanyID = @CountryCompanyID and KeyText='SiteURL'   
  
   SET @SourceProsUrl = 'https://www.sourcepros.com/en-us/' + 'Admin/Zipcode/Details/' + CAST(@ZipcodeID AS varchar(50))  
  
  SELECT @EmailBody = ViewContent  
             FROM ViewMaster WITH (NOLOCK)  
             WHERE ViewPath = '/Views/MailTemplate/Newzipcodeadded.cshtml'  
             AND CompanyID = 1;  
  
  
  -- Requirement and Candidate Details   
   DECLARE @CandidateName VARCHAR(150)= NULL;  
   DECLARE @CandidateFName VARCHAR(150)= NULL;  
            DECLARE @CandidateLName VARCHAR(150)= NULL;  
            DECLARE @Subject VARCHAR(50)= NULL;  
            DECLARE @EmailTo VARCHAR(1000)= NULL;  
   DECLARE @EmailCC VARCHAR(1000)= NULL;   
  
   SELECT @EmailTo = KeyValue From AppConfig WITH(NOLOCK) WHERE KeyText = 'RCI.Career.ZipcodeEmail' --AND CompanyID = @CompanyID  
   SELECT @careersiteurl = KeyValue From AppConfig WHERE KeyText = 'TalentArbor.JobSeeker.SiteURL' AND CompanyID = 1 
  
  SELECT TOP 1  
    @CandidateFName = CM.FirstName,  
    @CandidateLName = CM.LastName      
   FROM vw_CandidateBasicDetail CM WITH(NOLOCK)  
   WHERE CM.CandidateID = @CandidateID        
     
   SET @CandidateName = Concat(ISNULL(@CandidateFName,''),' ',ISNULL(@CandidateLName,''))  
   IF(@EmailBody IS NOT NULL)  
   BEGIN      
    DECLARE @EmailText VARCHAR(MAX)  
    SET @EmailText=@EmailBody  
  
    SET @Subject = 'Post code entered by candidate/user from portal';  
  
    SET @EmailText=REPLACE(@EmailText,'#CandidateName#',ISNULL(@CandidateName,''))   
    SET @EmailText=REPLACE(@EmailText,'#Siteurl#',ISNULL(@careersiteurl,''))   
    SET @EmailText=REPLACE(@EmailText,'#SourceprosLink#',ISNULL(@SourceProsUrl,''))   
         
      
    DECLARE @EID INT=0  
    EXEC Beta_usp_IU_EmailNotificationToUser    
     @EmailTo,  
     null,  
     null,  
     @Subject,  
     @EmailText,  
     @FromEmailID,  
     @UserID,  
     @CompanyID,  
     @EID OUTPUT  
   END  
  
     
  SET NOCOUNT OFF  
 END TRY  
  
 BEGIN CATCH  
  EXEC uspErrorHandling  
 END CATCH;  
END

GO

