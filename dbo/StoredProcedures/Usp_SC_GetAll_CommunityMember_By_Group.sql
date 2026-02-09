
CREATE PROCEDURE [Usp_SC_GetAll_CommunityMember_By_Group]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 20-12-2022
-- Description:	Get All Community Members by Client
-- EXEC Usp_SC_GetAll_CommunityMember_By_Group 1
-- =============================================
@CommunityGroupID AS INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
        select 
		   G.CommunityMemberID,
		   M.Email
		from CommunityMemberGroup G with(nolock) 
		inner join CommunityMemberMaster M with(nolock) 
		on G.CommunityMemberID = M.CommunityMemberID
        where CommunityGroupID = @CommunityGroupID		 
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

