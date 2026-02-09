


CREATE PROCEDURE [usp_GetAll_UserByAccountType]
-- =============================================
-- Author		: Nehal
-- Create date	: 12-01-2016
-- Description	: Get All user by account type
--Parameters	: Exec [usp_GetAll_UserByAccountType] 1
					
-- =============================================
 @ClientAccountTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			SELECT UM.UserID,
					UM.UserEmail,
					UM.[Password],
					LM.LocationName as OfficeLocation,
					UM.RoleID,
					UM.IsActive,
					UM.IsRemote,
					UM.DisplayUserName,
					UM.WorkPhone,
					UM.Extension,
					UM.CompanyID,
					UM.IsCallScriptEnabled,
					UCT.UserCompanyTxnID,
					UCT.UserID,
					UCT.ClientAccountTypeID,
					UCT.FromEmailID,
					UCT.IsActive,
					UCT.IsDefaultLogin
			FROM [dbo].USerMaster UM WITH (NOLOCK)
				LEFT OUTER JOIN UserCompanyTxn UCT WITH (NOLOCK) ON UCT.UserID = UM.UserID
				LEFT OUTER JOIN RoleMaster RM WITH (NOLOCK) ON RM.RoleID = UM.RoleID
				LEFT OUTER JOIN ClientAccountType CAT WITH (NOLOCK) ON CAT.ClientAccountTypeID = UCT.ClientAccountTypeID
				INNER JOIN LocationMaster LM WITH(NOLOCK) ON LM.LocationId = UM.LocationId
			WHERE UCT.ClientAccountTypeID = @ClientAccountTypeID
				AND UCT.IsActive = 1
			OPTION (RECOMPILE);
		SET NOCOUNT OFF;
	END TRY       
	BEGIN CATCH
		EXEC dbo.uspErrorHandling 
	END CATCH;
END

GO

