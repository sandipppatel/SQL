
CREATE PROCEDURE [Usp_SC_Get_CommunityMemberRoles_ByGroup]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 30-01-2023
-- Description:	Get the community roles by group
-- EXEC Usp_SC_Get_CommunityMemberRoles_ByGroup 4916, 1166

-- Revised History:
--  Name : Sunil Patel
--	Date : 15th Feb 2022
--	DESC : 1)Add column IsApproved and MemberActionID in where condition
-- =============================================
@CommunityMemberID AS INT = NULL,
@CommunityGroupID AS INT = NULL
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		SELECT
			CGM.CommunityRoleID
		   ,CGM.CommunityGroupMemberRoleTxnID
		   ,CGM.CommunityMemberID
		   ,CGM.CommunityGroupID
		   ,CRM.CommunityRoleText
		FROM CommunityGroupMemberRoleTxn CGM WITH (NOLOCK)
		INNER JOIN CommunityRoleMaster CRM WITH (NOLOCK)
			ON CGM.CommunityRoleID = CRM.CommunityRoleID
		WHERE CGM.CommunityMemberID = @CommunityMemberID
		AND CGM.CommunityGroupID = @CommunityGroupID
		AND ((CGM.IsApproved = 1 AND CGM.MemberActionID=2) OR CGM.CommunityRoleID=1)
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

