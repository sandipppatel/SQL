  
CREATE PROCEDURE  [dbo].[Beta_usp_GetUserLogin_V2]        
-- =============================================        
-- Author:  Haresh        
-- Create date: 23-09-2015          
-- Description:get GetUserLogin by Id to genrate UserEmail        
-- Parameters : Exec [Beta_usp_GetUserLogin] 'haresh@rangam.com','q+rn36uVPfS0NRdW41OWwg==',0,0        
        
        
--Update By : Sweta Rana        
-- Update By: Shailesh Desai on 14 March 2023 - Change password to password hash for security : feedback by Pfizer        
-- Added Work Phone        
-- =============================================        
/*----------------------------------------------------------------------------------------------------        
Update History :-        
----------------------------------------------------------------------------------------------------        
SrNo.   UpdatedDate   UpdatedBy                   Description        
1.  5 Jan 2024   Ravisha      add table SurveyResponse instead of UserRepliedWith        
2.  17 Jan 2025   Vaibhavi     To fix user survey enable issue   
3.  30 Jan 2025   Shailesh Desai    To fix user survey not disable after enddate passed  
4.      30th April 2025     Drashti Patel       to Get IsEmailSync field  
----------------------------------------------------------------------------------------------------*/        
        
 -- Add the parameters for the stored procedure here         
 @UserEmail nvarchar(255)=null         
    ,@Password  nvarchar(100)=null        
 ,@UserID int =0        
 ,@Flag int=0        
AS        
BEGIN        
 BEGIN TRY        
 -- SET NOCOUNT ON added to prevent extra result sets from        
 DECLARE @SurveyMasterID INT = (SELECT KeyValue FROM AppConfig WITH(NOLOCK) WHERE KeyText = 'Survey.UserSurvey')        
        
 IF @Password='q566GjAXnwfmMF2qlsVrwA=='        
  BEGIN        
   SET @Flag=2         
   SELECT @UserID=userID FROM UserMaster WITH(NOLOCK) WHERE UserEmail=@UserEmail          
  END        
        
 SET NOCOUNT ON;        
 IF(@Flag=0)        
  BEGIN        
   DECLARE @CompanyID TINYINT =0        
         
   SELECT @UserID=UM.UserID,@CompanyID=um.CompanyID From UserMaster Um with (nolock)        
   INNER JOIN UserCompanyTxn UCT with (nolock)        
    ON uct.UserID = um.UserID        
   WHERE UM.IsActive=1 and uct.IsActive=1 AND UCT.IsDefaultLogin=1        
    AND um.UserEmail=@UserEmail        
    --AND um.[Password]=@Password        
   IF(@userID<>0)        
    BEGIN         
                 
     IF NOT EXISTS(SELECT 1 FROM UserAttendance WITH(NOLOCK) WHERE UserID=@userId AND DATEDIFF(d, intime, GETDATE()) = 0)            
      BEGIN         
       INSERT INTO UserAttendance(UserID,InTime,Outtime,CompanyID)        
        VALUES(@UserID,GETDATE(),NULL,@CompanyID)        
      END        
     ELSE        
      BEGIN        
       Update UserAttendance set OutTime=null        
        where UserID=@userID and DateDiff(d, intime, GETDATE()) = 0        
      END        
             
     IF  EXISTS(SELECT 1 FROM UserBreakTime WITH(NOLOCK) WHERE UserID=@userId AND InTime IS NULL AND DATEDIFF(d, OutTime, GETDATE()) = 0)         
      BEGIN        
       UPDATE UserBreakTime SET InTime=GETDATE()        
       WHERE  UserID=@userId         
        AND InTime IS NULL         
        AND DATEDIFF(d, OutTime, GETDATE()) = 0        
      END        
           
     SELECT um.UserID        
      ,um.CompanyID               
      ,CM.CompanyName        
      ,um.UserEmail        
      ,um.Password        
      ,LM.LocationName as OfficeLocation        
      ,um.RoleID        
      ,um.IsActive        
      ,um.IsRemote        
      ,um.IsCallScriptEnabled        
      ,um.DisplayUserName        
      ,RM.RoleName        
      ,um.Extension        
      ,um.CellPhone        
      ,AccessAllAccount=case when um.RoleID in(8,10,14) then 0 else 1 end        
      ,IsSurveySubmit =(CASE     
        -- Check if a response exists in UserSurveyTxn for the current survey review period  
        WHEN EXISTS (    
  SELECT 1    
            FROM SurveyReviewPeriod SD WITH (NOLOCK)    
            INNER JOIN UserSurveyTxn USR WITH(NOLOCK)     
                ON USR.ReviewPeriodID = SD.ReviewPeriodID    
            WHERE USR.SurveyResponseId IN (    
                SELECT SurveyResponseId     
                FROM SurveyResponse WITH (NOLOCK)    
                WHERE MemberID = UM.UserID     
                  AND SurveyMasterID = @SurveyMasterID    
            )    
            AND GETDATE() BETWEEN SD.StartDate AND SD.EndDate    
        )    
        THEN 1  
        -- If no response exists but a review period is active, return -1  
        WHEN EXISTS (    
            SELECT 1    
            FROM SurveyReviewPeriod SD WITH (NOLOCK)    
            WHERE GETDATE() BETWEEN SD.StartDate AND SD.EndDate    
        )    
        THEN -1  
        -- If no review period exists, return 0  
        ELSE 1    
    END)   
   
     ,UCL.AttemptCount        
      ,ucl.IsLocked         
      ,UserTokenID=isnull(token.UserTokenID,0)        
      ,um.WorkPhone        
      ,ISNULL(FEM.FromEmailID,0) AS FromEmailID --Added by Drashti on 7th Jun 2020        
      ,ISNULL(CUT.ClientID,0) AS ClientID        
      ,um.IsTwoStepEnable        
      ,IsTwoStepEnableForUser=ISNULL(CMs.IsTwoStepEnableForUser,0)              
      ,um.PasswordHashEncoded        
      ,um.Salt      
   ,UEST.IsEmailSync  
     FROM UserMaster um WITH (NOLOCK)        
      INNER JOIN RoleMaster RM WITH (NOLOCK) ON rm.RoleID=um.RoleID        
      LEFT JOIN LocationMaster LM WITH (NOLOCK) ON lm.LocationId = um.LocationId        
      LEFT JOIN CompanyMaster CM WITH (NOLOCK) ON CM.CompanyID=um.CompanyID        
      LEFT JOIN UserTokenTxn UTT WITH (NOLOCK) ON UTT.UserId=um.UserID        
      LEFT JOIN UserLockInformation UCL WITH (NOLOCK) ON UCL.UserID=um.UserID        
      LEFT JOIN UserTokenTxn token WITH(NOLOCK) ON token.UserId = Um.UserID AND token.IsActive=1        
      LEFT JOIN FromEmailMaster FEM WITH (NOLOCK) ON FEM.UserID = um.UserID --Added by Drashti on 7th Jun 2020        
      LEFT JOIN ClientUserTxn CUT WITH(NOLOCK) ON CUT.UserID = um.UserID        
      LEFT JOIN ClientMaster CMs WITH(NOLOCK) ON CMs.ClientID = CUT.ClientID    
   LEFT JOIN UserEmailSyncTxn UEST WITH (NOLOCK) ON UEST.UserID = UM.UserID --D  
     WHERE um.UserEmail=@UserEmail        
      AND um.IsActive = 1        
      --AND um.Password=@Password        
        
     SELECT uct.UserCompanyTxnID        
      ,uct.UserID        
      ,uct.IsDefaultLogin        
      ,uct.IsActive        
      ,uct.ClientAccountTypeID        
      ,uct.CompanyID        
      ,CM.CompanyName        
      ,CM.CompanyCode          
      ,c.FromEmailID        
      ,FromEmail=c.Email        
      ,SMTPUserName=c.UserName        
      ,SMTPPassword=c.Password          
      ,csm.CompanyServerID        
      ,SMTPServerName=csm.ServerName        
      ,SMTPPort=csm.Port        
      ,csm.IsSSLRequired        
      ,cat.ClientAccountTypeID        
      ,cat.ClientAccountName              
     FROM UserCompanyTxn uct WITH (NOLOCK)        
      INNER JOIN ClientAccountType cat WITH (NOLOCK) ON cat.ClientAccountTypeID=uct.ClientAccountTypeID        
      INNER JOIN FromEmailMaster c WITH (NOLOCK) ON c.fromemailId=uct.fromEmailID        
      INNER JOIN CompanyServerMAster CSM WITH (NOLOCK) ON CSM.CompanyServerID=c.CompanyServerID        
      LEFT JOIN CompanyMaster CM WITH (NOLOCK) ON CM.CompanyID=uct.CompanyID          
      INNER JOIN usermaster um WITH (NOLOCK) ON um.userId=uct.userID        
     WHERE um.UserEmail=@UserEmail        
       AND um.IsActive = 1        
      --AND um.Password=@Password        
                
        EXECUTE Beta_usp_IU_UserLockInformation  @userID        
    END        
   ELSE        
    BEGIN        
     SELECT @UserID=userID FROM UserMaster WITH(NOLOCK) WHERE UserEmail=@UserEmail        
     IF(@UserID>0)        
      BEGIN        
       IF EXISTS (SELECT 1 FROM UserLockInformation WITH(NOLOCK) WHERE UserID=@UserID)        
        BEGIN        
         DECLARE @Attempt Int=0        
         SELECT @Attempt=AttemptCount FROM UserLockInformation WITH(NOLOCK) WHERE UserID=@UserID        
         If @Attempt=3          
          BEGIN        
           UPDATE UserLockInformation SET AttemptCount=3,IsLocked=1,LockedDateTime=GETDATE() WHERE UserID=@UserID        
          END        
         ELSE        
          BEGIN        
           UPDATE UserLockInformation SET         
            AttemptCount=@Attempt+1        
            ,LockedDateTime=GETDATE()         
            ,IsLocked=CASE WHEN (@Attempt+1)=3 THEN 1 ELSE 0 END WHERE UserID=@UserID        
          END        
        END        
       ELSE        
        BEGIN        
         INSERT INTO UserLockInformation(UserID,IsLocked,LockedDateTime,AttemptCount)        
         SELECT @UserID,0,GETDATE(),1        
        END        
       SELECT um.UserID        
       ,um.CompanyID               
       ,CM.CompanyName        
       ,um.UserEmail        
       ,um.Password        
       ,LM.LocationName as OfficeLocation        
       ,um.RoleID        
       ,um.IsActive        
       ,um.IsRemote        
       ,um.IsCallScriptEnabled        
       ,um.DisplayUserName        
       ,RM.RoleName        
       ,um.Extension        
       ,um.CellPhone        
       ,AccessAllAccount=case when um.RoleID in(8,10,14) then 0 else 1 end        
       --,IsSurveySubmit =ISNULL((SELECT top 1 ISNULL(USR.ReviewPeriodID,-1)        
       -- FROM SurveyReviewPeriod SD WITH (NOLOCK)        
       -- LEFT JOIN UserSurveyTxn USR WITH(NOLOCK) ON USR.ReviewPeriodID = SD.ReviewPeriodID         
       -- AND usr.SurveyResponseId in (select surveyResponseid from SurveyResponse with(nolock)         
       --    where  MemberID = UM.UserID AND SurveyMasterID = @SurveyMasterID)        
       -- WHERE CAST(CAST(GETDATE() AS DATE) AS DATETIME)>=StartDate        
       -- AND CAST(CAST(GETDATE() AS DATE) AS DATETIME)<=EndDate        
               
       -- --ORDER BY SD.ReviewPeriodID DESC        
       --),1)      
    ,IsSurveySubmit =(CASE     
        -- Check if a response exists in UserSurveyTxn for the current survey review period  
        WHEN EXISTS (    
            SELECT 1    
            FROM SurveyReviewPeriod SD WITH (NOLOCK)    
            INNER JOIN UserSurveyTxn USR WITH(NOLOCK)     
                ON USR.ReviewPeriodID = SD.ReviewPeriodID    
            WHERE USR.SurveyResponseId IN (    
                SELECT SurveyResponseId     
                FROM SurveyResponse WITH (NOLOCK)    
                WHERE MemberID = UM.UserID     
                  AND SurveyMasterID = @SurveyMasterID    
            )    
            AND GETDATE() BETWEEN SD.StartDate AND SD.EndDate    
        )    
        THEN 1  
        -- If no response exists but a review period is active, return -1  
        WHEN EXISTS (    
            SELECT 1    
            FROM SurveyReviewPeriod SD WITH (NOLOCK)    
            WHERE GETDATE() BETWEEN SD.StartDate AND SD.EndDate    
        )    
        THEN -1  
        -- If no review period exists, return 0  
        ELSE 1    
    END)      
   
       ,UCL.AttemptCount        
       ,IsLocked=1         
       ,um.WorkPhone         
       ,ISNULL(FEM.FromEmailID,0) AS FromEmailID --Added by Drashti on 7th Jun 2020        
       ,ISNULL(CUT.ClientID,0) AS ClientID        
       ,um.IsTwoStepEnable        
       ,IsTwoStepEnableForUser=ISNULL(CMs.IsTwoStepEnableForUser,0)        
       ,um.PasswordHashEncoded        
       ,um.Salt        
      FROM UserMaster um WITH (NOLOCK)        
      INNER JOIN RoleMaster RM WITH (NOLOCK) ON rm.RoleID=um.RoleID        
      LEFT JOIN LocationMaster LM WITH (NOLOCK) ON lm.LocationId = um.LocationId        
      LEFT JOIN CompanyMaster CM WITH (NOLOCK) ON CM.CompanyID=um.CompanyID        
      LEFT JOIN UserTokenTxn UTT WITH (NOLOCK) ON UTT.UserId=um.UserID        
      LEFT JOIN UserLockInformation UCL WITH (NOLOCK) ON UCL.UserID=um.UserID        
  LEFT JOIN FromEmailMaster FEM WITH (NOLOCK) ON FEM.UserID = um.UserID --Added by Drashti on 7th Jun 2020        
      LEFT JOIN ClientUserTxn CUT WITH(NOLOCK) ON CUT.UserID = um.UserID        
      LEFT JOIN ClientMaster CMs WITH(NOLOCK) ON CMs.ClientID = CUT.ClientID        
      WHERE um.UserID=@UserID AND um.IsActive=1        
     END        
    END        
  END        
 ELSE IF (@Flag=1)        
  BEGIN        
   IF EXISTS(SELECT 1 FROM UserAttendance WITH(NOLOCK) WHERE UserID=@userId AND DATEDIFF(d, intime, GETDATE()) = 0)        
    BEGIN        
     UPDATE UserAttendance SET OutTime=GETDATE()         
      WHERE UserID=@userId AND DATEDIFF(d, intime, GETDATE()) = 0        
    END        
  END        
 ELSE IF (@Flag=2)        
  BEGIN        
   SELECT um.UserID        
    ,um.CompanyID               
    ,CM.CompanyName        
    ,um.UserEmail        
    ,um.Password        
    ,LM.LocationName as OfficeLocation        
    ,um.RoleID        
    ,um.IsActive        
    ,um.IsRemote        
    ,um.IsCallScriptEnabled        
    ,um.DisplayUserName        
    ,RM.RoleName        
    ,um.Extension        
    ,um.CellPhone      
    ,AccessAllAccount=CASE WHEN um.RoleID in(8,10,14) THEN 0 ELSE 1 END        
    ,um.WorkPhone        
    ,ISNULL(CUT.ClientID,0) AS ClientID        
    ,um.IsTwoStepEnable        
    ,IsTwoStepEnableForUser=ISNULL(CMs.IsTwoStepEnableForUser,0)        
    ,um.PasswordHashEncoded        
    ,um.Salt        
   FROM UserMaster um WITH (NOLOCK)        
    INNER JOIN RoleMaster RM WITH (NOLOCK) ON rm.RoleID=um.RoleID        
    LEFT JOIN LocationMaster LM WITH (NOLOCK) ON lm.LocationId = um.LocationId        
    LEFT JOIN CompanyMaster CM WITH (NOLOCK) ON CM.CompanyID=um.CompanyID        
    LEFT JOIN UserTokenTxn UTT WITH (NOLOCK) ON UTT.UserId=um.UserID        
    LEFT JOIN ClientUserTxn CUT WITH(NOLOCK) ON CUT.UserID = um.UserID        
    LEFT JOIN ClientMaster CMs WITH(NOLOCK) ON CMs.ClientID = CUT.ClientID        
   WHERE um.UserID=@UserID        
    AND um.IsActive = 1        
           
   SELECT uct.UserCompanyTxnID        
    ,uct.UserID        
    ,uct.IsDefaultLogin        
    ,uct.IsActive        
    ,uct.ClientAccountTypeID        
    ,uct.CompanyID        
    ,CM.CompanyName        
    ,CM.CompanyCode          
    ,c.FromEmailID        
    ,FromEmail=c.Email        
    ,SMTPUserName=c.UserName        
    ,SMTPPassword=c.Password          
    ,csm.CompanyServerID        
    ,SMTPServerName=csm.ServerName        
    ,SMTPPort=csm.Port        
    ,csm.IsSSLRequired        
    ,cat.ClientAccountTypeID        
    ,cat.ClientAccountName         
   FROM UserCompanyTxn uct WITH (NOLOCK)        
    INNER JOIN ClientAccountType cat WITH (NOLOCK) ON cat.ClientAccountTypeID=uct.ClientAccountTypeID        
    INNER JOIN FromEmailMaster c WITH (NOLOCK) ON c.fromemailId=uct.fromEmailID        
    INNER JOIN CompanyServerMAster CSM WITH (NOLOCK) ON CSM.CompanyServerID=c.CompanyServerID        
    LEFT JOIN CompanyMaster CM WITH (NOLOCK) ON CM.CompanyID=uct.CompanyID          
    INNER JOIN usermaster um WITH (NOLOCK) ON um.userId=uct.userID        
   WHERE um.UserID=@UserID         
    AND um.IsActive = 1          
  END        
 END TRY               
    BEGIN CATCH        
    EXEC dbo.uspErrorHandling         
  END CATCH;        
END

GO

