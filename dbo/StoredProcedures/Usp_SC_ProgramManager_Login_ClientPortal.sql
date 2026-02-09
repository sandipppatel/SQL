  
CREATE PROCEDURE[Usp_SC_ProgramManager_Login_ClientPortal]  
-- =============================================  
-- Author:  Suchit Khunt  
-- Create date: 12-03-2023  
-- Description: Program Manager Login for Client Portal  
-- EXEC Usp_SC_ProgramManager_Login_ClientPortal 'pradeepm+pfizer@rangam.com'  
-- =============================================  
@Email NVARCHAR(255) = ''  
AS  
BEGIN  
 SET NOCOUNT ON;  
 BEGIN TRY  
  SELECT TOP 1  
   UM.DisplayUserName  
     ,UM.RoleID  
     ,UM.UserID  
     ,UM.UserEmail  
     ,UM.CompanyID  
     ,UM.IsActive  
     ,UM.PasswordHashEncoded  
     ,UM.Salt  
	 ,ISNULL(cav.IsVerify, 1) AS IsUserVerified
     ,ISNULL(CUT.ClientID, 0) AS ClientID  
     ,UserCompanyIsActive =  
   CASE  
  
    WHEN RM.CompanyUserTypeID = 2 AND  
     ISNULL((SELECT TOP 1  
       CST.ClientStatusMasterId  
      FROM ClientStatusTxn CST WITH (NOLOCK)  
      WHERE CST.ClientID = Client.ClientID  
      ORDER BY 1 DESC)  
     , 0) <> 2 THEN 0  
    WHEN (RM.CompanyUserTypeID = 3 OR  
     RM.CompanyUserTypeID = 4) AND  
     com.IsActive <> 1 THEN 0  
    ELSE UM.IsActive  
   END,
   uat.StatusID AS UserApprovalStatus
  FROM UserMaster UM WITH (NOLOCK)  
  INNER JOIN RoleMaster RM WITH (NOLOCK)  
   ON RM.RoleID = UM.RoleID  
  LEFT JOIN ClientUserTxn CUT WITH (NOLOCK)  
   ON UM.UserID = CUT.UserID  
  LEFT JOIN ClientMaster Client WITH (NOLOCK)  
   ON Client.ClientID = CUT.ClientID  
    AND Client.IsActive = 1  
  LEFT JOIN CompanyMaster com WITH (NOLOCK)  
   ON com.CompanyID = UM.CompanyID  
   LEFT JOIN CandidateAppVerification cav WITH (NOLOCK)  
   ON cav.VerificationEmail = UM.UserEmail
   LEFT JOIN UserApprovalTxn uat 
   ON uat.UserID = UM.UserID
  WHERE UM.UserEmail = @Email;  
 END TRY  
 BEGIN CATCH  
  EXEC uspErrorHandling;  
 END CATCH;  
 SET NOCOUNT OFF;  
END

GO

