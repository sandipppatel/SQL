
CREATE PROCEDURE [Usp_SC_GetAll_CommunityRolesofUser]
-- =============================================
-- Author:		Vishakha Thorave
-- Create date:	1 May 2022
-- Description:	GetAll CommunityRoles for Community Member 
-- EXEC Usp_SC_GetAll_CommunityRolesofUser 5184
-- =============================================
-- Add the parameters for the stored procedure here
@UserID INT = 0
AS
     BEGIN
         SET NOCOUNT ON;
         BEGIN TRY
            select distinct CommunityRoleID
            from Usermaster u WITH(NOLOCK)
			inner join UserCommunityMappingTxn ucm WITH(NOLOCK)
				on u.UserID = ucm.UserID
            inner join CommunityMemberRoleTxn rx WITH(NOLOCK)
				on rx.CommunityMemberID = ucm.CommunityMemberID
            WHERE  u.UserID = @UserID    
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;
         END CATCH;
         SET NOCOUNT OFF;
     END

GO

