
CREATE PROCEDURE [Usp_SC_GetAll_MemberCount_By_Group]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 30 JAN 2023
-- Description	:	Get All Community Members count by group
-- EXEC Usp_SC_GetAll_MemberCount_By_Group 1
-- =============================================
@CommunityGroupID AS INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		
		
		SELECT Count(0) as CountMember,1 as InRole,'Admins & Moderators' as Title
		FROM CommunityGroupMemberRoleTxn CGR WITH(NOLOCK)
		INNER JOIN CommunityMemberGroup CGM WITH(NOLOCK)
			ON CGM.CommunityGroupID=CGR.CommunityGroupID
			AND CGM.CommunityMemberID=CGR.CommunityMemberID
		WHERE CGM.IsActive=1 
			AND CGR.CommunityGroupID = @CommunityGroupID	
			AND CommunityRoleID in(1,14) AND ISNULL(CGR.MemberActionID,2)=2--admin and moderator
		UNION All 
		SELECT Count(0)as CountMember,2 as InRole,'Everyone' as Title 
		FROM CommunityMemberGroup CGM WITH(NOLOCK)
		INNER JOIN CommunityMemberActivation CMA WITH(NOLOCK)
			ON CMA.communityMemberID=CGM.CommunityMemberID
		WHERE  CGM.IsActive=1 AND CMA.IsActive=1
			and CGM.CommunityGroupID = @CommunityGroupID	
		UNION All SELECT Count(0)as CountMember,3 as InRole,'New Members' as Title 
		FROM CommunityMemberGroup CGM WITH(NOLOCK)
			WHERE CGM.CommunityGroupID = @CommunityGroupID	
				--AND CommunityMemberID NOT IN(select CommunityMemberID 
				--FROM CommunityGroupMemberRoleTxn WITH(NOLOCK)
				--WHERE CommunityGroupID = @CommunityGroupID	)
					AND CGM.JoinedDate>=DateAdd(day,-10,Getdate()) and CGM.IsActive=1	 
		UNION All 
			SELECT Count(0) as CountMember,4 as InRole,'Deactivated Members' as Title 
			FROM CommunityMemberGroup CGM WITH(NOLOCK)
				INNER JOIN CommunityMemberActivation CMA WITH(NOLOCK)
					ON CMA.CommunityMemberID=CGM.CommunityMemberID
				WHERE CGM.CommunityGroupID = @CommunityGroupID	
				AND CGM.IsActive=0 AND CMA.IsActive=0
				--AND CommunityMemberID NOT IN(select CommunityMemberID FROM CommunityGroupMemberRoleTxn WITH(NOLOCK)
				--	WHERE CommunityGroupID = @CommunityGroupID	)		
		UNION All 
		SELECT Count(0)as CountMember,5 as InRole,'Other Members' as Title 
		FROM CommunityMemberGroup CGM WITH(NOLOCK)
		INNER JOIN CommunityMemberActivation CMA WITH(NOLOCK)
			ON CMA.communityMemberID=CGM.CommunityMemberID
		WHERE CGM.CommunityGroupID = @CommunityGroupID	
			AND CGM.IsActive=1 AND CMA.IsActive=1
			AND CGM.CommunityMemberID NOT IN (SELECT CommunityMemberID 
			FROM CommunityGroupMemberRoleTxn WITH(NOLOCK)
				WHERE CommunityGroupID = @CommunityGroupID and CommunityRoleID  in(1,14) AND ISNULL(MemberActionID,2)=2--admin and moderator)
		)
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

