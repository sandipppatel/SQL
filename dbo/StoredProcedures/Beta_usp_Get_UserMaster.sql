 CREATE PROCEDURE  [dbo].[Beta_usp_Get_UserMaster]    
 -- =============================================    
 -- Created By : Nikita Shah    
 -- Create date : 27-01-2016    
 -- Description : UserMaster for individual UserID    
 -- Parameters : Exec [Usp_Get_UserMaster]  @UserID=1078    
 -- Updated By : Sandip Patel (Get Location based on UserID)    
     --Shailesh Desai(Get StartDate & EndDate based on UserID from RemoteUserLogin)    
     --Shailesh Desai(14-10-2016 - Get User Cell Phone)    
     --Sweta Rana(23-10-2019 -- Get LinkedIn Profile)    
     --Exec Beta_usp_Get_UserMaster 56,'test@test.com'    
  
--Updated sp with nec columns OB 07-Nov-2024 by Aravindhan. R    
--Updated by Drashti on 15th April 2025 for table UserEmailSyncTxn   
  
 -- =============================================    
 @UserID INT = 0    
 ,@Email VARCHAR(255)=null    
AS    
BEGIN    
 BEGIN TRY    
  SET NOCOUNT ON;    
    
  SELECT um.UserID    
   ,um.UserEmail    
   ,um.Password    
   ,um.LocationID ----LM.LocationName    
   ,um.RoleID    
   ,um.IsActive    
   ,um.IsRemote    
   ,um.DisplayUserName    
   ,um.WorkPhone    
   ,um.Extension    
   ,um.CompanyID    
   ,um.IsCallScriptEnabled    
   ,(select top 1 IsEligible from UserIncentive where UserID=um.UserID order by EffectiveDate desc) as IsEligibleForIncentive    
   , (select top 1 UserActiveFromID from UserActiveFrom where UserID=um.UserID order by UserActiveFromDate desc) as UserActiveFromID    
   ,isnull((select top 1 ParentUserID from UserReportAuthority where UserID=um.UserID),null) as ReportTo    
   ,CONVERT(VARCHAR(10),RemoteUserLogin.StartDate,101) as StartDate    
   ,CONVERT(VARCHAR(10),RemoteUserLogin.EndDate,101) as EndDate    
   ,um.CellPhone    
   ,um.LinkedInProfileUrl as LinkedInProfileUrl    
   ,StateAlerts= STUFF(    
                 (SELECT ',' + convert(varchar,StateID) FROM UserAlerts Where UserID=UM.UserID    
      FOR XML PATH ('')), 1, 1, ''    
               )     
   ,um.IsTwoStepEnable    
   ,IsTwoStepEnableForUser=ISNULL(CMs.IsTwoStepEnableForUser,0)    
   ,um.PasswordHashEncoded    
   ,um.Salt    
   ,um.CountryID  
   ,um.StateID  
   ,um.CityID  
   ,jtm.JobTitleText  
   ,RM.CompanyUserTypeID AS UserTypeID  
   ,UEST.IsEmailSync  
   ,FEM.Password AS PersonalPassword  
   ,FEM.Email AS PersonalEmail  
  FROM UserMaster um WITH (NOLOCK)     
   INNER JOIN Rolemaster RM WITH(NOLOCK) ON RM.RoleID = um.RoleID  
   LEFT OUTER JOIN RemoteUserLogin WITH (NOLOCK) ON um.UserID = RemoteUserLogin.UserID    
   LEFT JOIN ClientUserTxn CUT WITH(NOLOCK) ON CUT.UserID = um.UserID    
   LEFT JOIN ClientMaster CMs WITH(NOLOCK) ON CMs.ClientID = CUT.ClientID    
   LEFT JOIN JobTitleMaster JTM WITH(NOLOCK) ON JTM.JobTitleID = um.JobTitleID  
   LEFT JOIN UserEmailSyncTxn UEST WITH (NOLOCK) ON UEST.UserID = um.UserID    
   LEFT JOIN FromEmailMaster FEM WITH (NOLOCK) ON FEM.UserID = UM.UserID and FEM.IsPersonalEmail = 1 and FEM.IsActive = 1  
  ----left outer join UserIncentive ui WITH (NOLOCK) on ui.UserID=um.UserID    
  ----left outer join UserActiveFrom uaf WITH (NOLOCK) on uaf.UserID=um.UserID    
  --LEFT OUTER JOIN LocationMaster LM WITH(NOLOCK) ON LM.LocationId = UM.LocationID    
  WHERE um.UserID = @UserID    
  or (um.UserEmail=@Email and um.IsActive=1)    
    
   --Select UserSignatureID    
   --  ,UserSignatureTitle    
   --  ,UserSignatureDescription    
   --  ,IsDefaultSelection    
   --  ,UserID    
   -- from UserSignature where UserID = @UserID    
    
    
  SELECT  uct.UserCompanyTxnID    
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
  WHERE UM.UserID = @UserID    
    
 END TRY    
    
 BEGIN CATCH    
  EXEC dbo.Usperrorhandling    
 END CATCH;    
END

GO

