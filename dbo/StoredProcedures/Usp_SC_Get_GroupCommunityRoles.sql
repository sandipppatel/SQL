
CREATE PROCEDURE [Usp_SC_Get_GroupCommunityRoles]
-- =============================================
-- Author		: vishakha Thorave
-- Create date	: 11-March-2024
-- Description	: Get roles for grp
--Parameters	: Exec [Usp_SC_Get_GroupCommunityRoles] 1311
-- =============================================
@CommunityGroupID INT = 0
AS
     BEGIN
         BEGIN TRY
             SET NOCOUNT ON;
          SELECT 
			GRT.CommunityMemberID,
			CRM.CommunityRoleID,
			CommunityRoleText  
		  from 
			CommunityGroupMemberRoleTxn GRT WITH (NOLOCK) 
		  Inner Join CommunityRoleMaster CRM WITH (NOLOCK)
			ON GRT.CommunityRoleID = CRM.CommunityRoleID
		  where  GRT.CommunityGroupID = @CommunityGroupID
         END TRY
         BEGIN CATCH
             EXEC dbo.Usperrorhandling;        
         END CATCH;
     END;

GO

