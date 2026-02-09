
CREATE PROCEDURE [Usp_SC_GetAll_CommunityGroupMemberRole_By_GroupAndMember]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 30 JAN 2023
-- Description	:	Get All Community Members count by group
-- EXEC Usp_SC_GetAll_CommunityGroupMemberRole_By_GroupAndMember 1223,9541
-- Included Mentor Desc column by aravindhan on 21-Feb-2023
-- =============================================
@CommunityGroupID AS INT = 0
,@CommunityMemberID INT=0
,@MemberID INT=0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		Declare @RoleExist INT=0
		Declare @IsAdminRole INT=0
		
		IF EXISTS(SELECT 1 FROM CommunityGroupMemberRoleTxn WITH(NOLOCK) WHERE CommunityMemberID=@MemberID AND CommunityRoleID=14 
			AND CommunityGroupID=@CommunityGroupID)
			BEGIN
				SET @RoleExist=2
			END
		IF @CommunityMemberID=@MemberID AND EXISTS(SELECT 1 FROM CommunityGroupMemberRoleTxn WITH(NOLOCK) WHERE CommunityMemberID=@MemberID AND CommunityRoleID=1 AND CommunityGroupID=@CommunityGroupID)
			BEGIN
				SET @RoleExist=1
				SET @IsAdminRole=1
			END
		ELSE IF EXISTS(SELECT 1 FROM CommunityGroupMemberRoleTxn WITH(NOLOCK) WHERE CommunityMemberID=@MemberID AND CommunityRoleID=1 AND CommunityGroupID=@CommunityGroupID)
			BEGIN
				SET @RoleExist=2
				SET @IsAdminRole=0
			END
		

		select cm.CommunityRoleID
			,CommunityRoleText
			,cm.Description
			,CommunityGroupMemberRoleTxnID
			,@CommunityMemberID as CommunityMemberID
			,@CommunityGroupID as CommunityGroupID
			,cc.Description AS MentorDescription
		FROM communityRoleMAster cm WITH(NOLOCK)
		LEFT JOIN CommunityGroupMemberRoleTxn cc WITH(NOLOCK)
			ON cc.CommunityMemberID=@CommunityMemberID AND cc.CommunityGroupID=@CommunityGroupID
				AND ISNULL(cc.MemberActionID,2)=2
			AND  CC.CommunityRoleID=cm.CommunityRoleID
		where (
			(@RoleExist=1 AND @IsAdminRole=1 AND cm.CommunityRoleID in(4,5,2,1,14))
			OR (@RoleExist=2  AND cm.CommunityRoleID in(4,5,2,14))
			OR (@RoleExist=0 AND cm.CommunityRoleID in(4,5,2))
			)
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

