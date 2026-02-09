
CREATE PROCEDURE [Beta_Usp_GetUserLoginForCMSAdmin]
-- =============================================
-- Author:		Apeksha Patel
-- Create date: 27-Aug-2020 
-- Description:get GetUserLogin by Id to genrate UserEmail
-- Parameters	: Exec [Beta_Usp_GetUserLoginForCMSAdmin] 'drashtipatel@rangam.com','MZfLWPl3j3UuTt5b+wyd3A=='
-- Updated By	: Shailesh Desai For Getting User Without Password
-- =============================================
-- Add the parameters for the stored procedure here	
@UserEmail NVARCHAR(255) = NULL
--@Password  NVARCHAR(100) = NULL
AS
     BEGIN
         BEGIN TRY
             -- SET NOCOUNT ON added to prevent extra result sets from
             SET NOCOUNT ON;
             BEGIN
                 SELECT um.UserID,
                        um.CompanyID,
                        CM.CompanyName,
                        um.UserEmail,
                        um.Password,
                        LM.LocationName AS OfficeLocation,
                        um.RoleID,
                        um.IsActive,
                        um.IsRemote,
                        um.IsCallScriptEnabled,
                        um.DisplayUserName,
                        RM.RoleName,
                        um.Extension,
                        um.CellPhone,
                        um.WorkPhone,
						um.PasswordHashEncoded,
						um.Salt
                 FROM UserMaster um WITH (NOLOCK)
                      INNER JOIN UserCompanyTxn UCT WITH (NOLOCK) ON uct.UserID = um.UserID
                      INNER JOIN RoleMaster RM WITH (NOLOCK) ON rm.RoleID = um.RoleID
                      LEFT JOIN LocationMaster LM WITH (NOLOCK) ON lm.LocationId = um.LocationId
                      LEFT JOIN CompanyMaster CM WITH (NOLOCK) ON CM.CompanyID = um.CompanyID
                 WHERE um.UserEmail = @UserEmail
                       --AND um.Password = @Password
                       AND UM.IsActive = 1
                       AND uct.IsActive = 1
                       AND UCT.IsDefaultLogin = 1;
             END;
             SET NOCOUNT OFF;
         END TRY
         BEGIN CATCH
             EXEC dbo.uspErrorHandling;
         END CATCH;
     END;

GO

