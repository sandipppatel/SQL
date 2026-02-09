CREATE PROCEDURE [usp_Consultanst_Notification_For_Update_Details]   
/*  
Author  : Haresh Kyada  
Created ON. : 20/03/2018  
Description : Consultants detail updated then send mail to HR/Payroll  
*/  
 @CandidateID INT = 0  
,@Email VARCHAR(255) = NULL  
,@Home VARCHAR(15) = NULL  
,@Mobile VARCHAR(15) = NULL  
,@Address1 VARCHAR(200) = NULL  
,@ZIPCode NVARCHAR(15) = NULL  
,@ZIPCodeID INT = 0  
AS  
  
BEGIN  
  BEGIN TRY  
    SET NOCOUNT ON  
      
 DECLARE @CandidateIsHired INT=0  
 SELECT @CandidateIsHired =CandidateID FROM vw_HiredCandidateList hired   
 WHERE hired.CandidateID = @CandidateID  
  
 IF(@CandidateIsHired>0)  
  BEGIN  
  
   DECLARE @EmailBody VARCHAR(MAX), @SiteUrl VARCHAR(100) = ''  
  
   SELECT @EmailBody=EmailAlertText from EmailAlertsTemplate where EmailAlertType=3  
  
   --Set @EmailBody=REPLACE(@EmailBody,'#CandidateList#',@body)  
   SELECT  @EmailBody=  
    Replace(  
    REPLACE(  
     REPLACE(  
     REPLACE(  
     REPLACE(@EmailBody,'#CandidateName#','<a href="'+@SiteUrl+'TalentManagement/Candidate/Details/'+ str(@CandidateIsHired)+ '" style="text-decoration: underline;" target="_blank">' + isnull(CandidateName,isnull(Email,'')) + '</a>')  
     ,'#Mobile#',isnull(stuff(stuff(isnull(@mobile,''), 4, 0, '-'), 8, 0, '-'),''))  
     ,'#Home#',isnull(stuff(stuff(isnull(@Home,''), 4, 0, '-'), 8, 0, '-'),''))  
     ,'#Address#',isnull(@Address1,'') + ' '+ isnull(@ZipCode,''))  
     ,'#CandidateEmail#',isnull(@Email,''))  
   FROM vw_CandidateBasicDetail CM  
   WHERE cm.CandidateID=@CandidateIsHired  
    
   DECLARE @IsUpdate BIT=0  
  
   IF NOT EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Email=@Email and CandidateID=@CandidateIsHired)  
    BEGIN  
     SET @IsUpdate=1  
    END  
   ELSE IF NOT EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Mobile=@Mobile and CandidateID=@CandidateIsHired)  
    BEGIN  
     PRINT 'mobile is changed'  
     SET @IsUpdate=1  
    END  
   ELSE IF NOT EXISTS(SELECT 1 FROM CandidateMaster WITH(NOLOCK) WHERE Home=@Home and CandidateID=@CandidateIsHired)  
    BEGIN  
     PRINT 'Home is changed'  
     SET @IsUpdate=1  
    END  
   ELSE   
    BEGIN  
     DECLARE @addID INT,@ZipID int,@newZipID int=0,@add1 varchar(500)  
     SELECT @addID=AddressID FROM CandidateContactTxn WITH(NOLOCK) WHERE CandidateID=@CandidateIsHired  
      
     SELECT @add1=Address1,@newZipID=ZIPCodeID FROM AddressMaster WITH(NOLOCK) WHERE addressid=@addID  
  
     IF(@ZIPCodeID = 0)  
     BEGIN  
      SELECT @ZipID=ZIPCodeID FROM ZIPCodeMaster WITH(NOLOCK) WHERE ZIPCode=@ZipCode  
     END  
     ELSE  
     BEGIN  
      SET @ZipID = @ZIPCodeID  
     END  
      
     IF (@ZipID<>@newZipID or @Address1<>@add1)  
      BEGIN  
       PRINT 'address is changed'  
       SET @IsUpdate=1  
      END  
    END  
  
   IF(@IsUpdate=1 AND @EmailBody IS NOT NULL)  
    BEGIN  
     DECLARE @EmailNotificationToUserID INT=0  
     EXEC usp_IU_EmailNotificationToUser   
      @EmailTo='hr@rangam.com',  
      @EmailBCC =NULL,  
      @EmailCC =NULL,  
      @EmailSubject ='Consultants details updated in Sourcepros',  
      @EmailBody =@EmailBody,  
      @FromEmailID =1,  
      @SenderUserID=55,--default auto generated user due to not allowed NULL  
      @ID = @EmailNotificationToUserID OUTPUT  
    END  
  END  
  
  END TRY  
  BEGIN CATCH  
    EXEC uspErrorHandling  
  END CATCH;  
END

GO

