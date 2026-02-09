
CREATE PROCEDURE [Usp_SC_GetAll_CommunityGroupMemberId_ByRoles]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 09-03-2023
-- Description:	Get all community admin
-- EXEC Usp_SC_GetAll_CommunityGroupMemberId_ByRoles 3317, '1,14'
-- =============================================
@CommunityGroupID AS INT,
@RoleIds AS NVARCHAR(1000) = NULL
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		 
		SELECT CommunityMemberID FROM CommunityGroupMemberRoleTxn WITH(NOLOCK)
			WHERE CommunityRoleID IN (SELECT Data FROM dbo.split(@RoleIds,',')) AND CommunityGroupID = @CommunityGroupID;

			 
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

