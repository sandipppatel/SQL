CREATE PROCEDURE [Beta_Usp_GetUserLoginForCMSAdminAutoLogin]
-- =============================================
-- Author:		Apeksha Patel
-- Create date: 27-Aug-2020 
-- Description:get Beta_Usp_GetUserLoginForCMSAdminAutoLogin
-- Parameters	: Exec Beta_Usp_GetUserLoginForCMSAdminAutoLogin 21
-- =============================================
-- Add the parameters for the stored procedure here	
@UserId int= NULL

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
                        um.WorkPhone
                 FROM UserMaster um WITH (NOLOCK)
                      INNER JOIN UserCompanyTxn UCT WITH (NOLOCK) ON uct.UserID = um.UserID
                      INNER JOIN RoleMaster RM WITH (NOLOCK) ON rm.RoleID = um.RoleID
                      LEFT JOIN LocationMaster LM WITH (NOLOCK) ON lm.LocationId = um.LocationId
                      LEFT JOIN CompanyMaster CM WITH (NOLOCK) ON CM.CompanyID = um.CompanyID
                 WHERE um.UserID = @UserId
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

