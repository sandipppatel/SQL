  
  
     
CREATE PROCEDURE[dbo].[Usp_SC_SupportProvider_Get_UserLogin]        
-- =============================================        
-- Author  : Shilpa Kulkarni       
-- Create date : 14 MAY 2024        
-- Description : Login for support provider        
-- Parameters : Exec [Usp_SC_SupportProvider_Get_UserLogin] 'AugTest@gmail.com'  
-- =============================================
-- Change History:
-- Date         Author            Description
-- ------------ ----------------- ----------------------------------------------
-- 14-MAY-2024  Shilpa Kulkarni   Initial version
-- 28-MAY-2025  Haresh Kyada       Added State select for user
--                                
-- =============================================
-- =============================================        
@UserEmail VARCHAR(255) = NULL        
AS        
BEGIN        
 BEGIN TRY        
  IF (@UserEmail = '')        
  BEGIN        
   SET @UserEmail = NULL;        
  END;        
  IF (@UserEmail IS NOT NULL)        
  BEGIN        
   SELECT TOP 1        
    um.UserID        
      ,um.DisplayUserName        
      ,um.IsActive        
      ,um.UserEmail        
      ,um.WorkPhone AS PhoneNumber        
      ,rm.RoleID        
      ,rm.RoleName        
      ,rm.CompanyUserTypeID        
      ,LS.TimeZone        
      ,LS.DateFormat        
      ,LS.TimeFormat        
      ,LS.Language        
      ,Identifier = ISNULL(TZ.Identifier, 'Eastern Standard Time')        
      ,TZ.StandardName TimeZoneName        
      ,ISNULL(UAT.StatusID, 1) AS AccountStatusID  /* PendingApproval = 1, Approved = 2, Declined = 3 */        
      ,CAV.IsVerify AS IsUserVerified             
      --,2 as AccountStatusID        
      --,1 as IsUserVerified        
      ,RolesTxn = STUFF((SELECT        
      ',' + CONVERT(VARCHAR(10), Roles.RoleID)        
     FROM ManageUserRoleTxn Roles WITH (NOLOCK)        
     WHERE Roles.UserID = um.UserID        
     FOR XML PATH (''))        
    , 1, 1, '')        
      ,um.PasswordHashEncoded        
      ,um.Salt        
      ,um.CompanyID        
      ,um.CountryID        
      ,spm.SupportProviderName        
      ,spm.IsVerify IsCompanyApproved        
      ,spm.IsActive IsCompanyActive      
   ,IsVMP = ISNULL(spm.IsVMP, 0)       
   ,TalentChannelID =3      
   ,spm.SupportProviderId AS SupportProviderID 
   ,SM.StateName
   ,SM.StateShortName
   ,SM.StateID
 FROM SupportProviderUserTxn spU INNER JOIN     
   UserMaster um WITH (NOLOCK) ON  spu.UserID = um.UserID      
   INNER JOIN RoleMaster rm WITH (NOLOCK)        
    ON um.RoleID = rm.RoleID        
   LEFT JOIN StateMaster SM WITH(NOLOCK)
	ON SM.StateID=UM.StateID
   INNER JOIN SupportProviderMaster spm WITH (NOLOCK)        
    ON spm.SupportProviderID = spu.SupportProviderID        
   LEFT JOIN LocalSettings LS WITH (NOLOCK)        
    ON LS.USERID = um.UserID        
   LEFT JOIN TimeZone TZ WITH (NOLOCK)        
    ON TZ.id = LS.TimeZone        
   LEFT JOIN UserApprovalTxn UAT WITH (NOLOCK)        
    ON UAT.UserID = um.UserID        
   LEFT JOIN CandidateAppVerification CAV WITH (NOLOCK)        
    ON CAV.VerificationEmail = um.UserEmail        
   WHERE um.UserEmail = @UserEmail        
   AND rm.CompanyUserTypeID = 3        
  END;        
 END TRY        
 BEGIN CATCH        
  EXEC dbo.uspErrorHandling;        
 END CATCH;        
END;

GO

