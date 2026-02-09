
CREATE PROCEDURE [Usp_SC_GetAll_Community_MemberCount]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 30 JAN 2023
-- Description	:	Get All Community Members count by group
-- EXEC Usp_SC_GetAll_Community_MemberCount 1
-- =============================================
@CommunityClientID AS INT = 0
,@CommunityGroupID AS INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	BEGIN TRY
		
		IF(@CommunityGroupID>0)
			BEGIN
				EXEC Usp_SC_GetAll_MemberCount_By_Group @CommunityGroupID
			END
		ELSE
			BEGIN
				SELECT Count(0) as CountMember,1 as InRole,'Admins & Moderators' as Title
				FROM CommunityMemberMaster CMM WITH(NOLOCK)
				INNER JOIN CommunityClientMemberTxn CCMT WITH(NOLOCK)
					ON CCMT.CommunityMemberID=CMM.CommunityMemberID		
				INNER JOIN CommunityMemberRoleTxn CGR WITH(NOLOCK)
					ON CGR.CommunityMemberID=CMM.CommunityMemberID
				
				INNER JOIN CommunityMemberActivation CMA WITH(NOLOCK)
							ON CMA.CommunityMemberID=CMM.CommunityMemberID	
				WHERE CCMT.CommunityClientID = @CommunityClientID	
					AND CGR.CommunityRoleID IN(1,14) AND ISNULL(CGR.MemberActionID,2)=2--admin and moderator
				AND CMA.IsActive=1
				UNION All 
				SELECT Count(0) as CountMember,2 as InRole,'Community Members' as Title
				FROM CommunityMemberMaster CMM WITH(NOLOCK)
				INNER JOIN CommunityClientMemberTxn CCMT WITH(NOLOCK)
					ON CCMT.CommunityMemberID=CMM.CommunityMemberID		
				INNER JOIN (
					SELECT Min(CommunityRoleID) as CommunityRoleID,CommunityMemberID
					FROM  CommunityMemberRoleTxn CGR WITH(NOLOCK)
					WHERE CommunityMemberID NOT IN(SELECT CommunityMemberID FROM CommunityMemberRoleTxn CMM WITH(NOLOCK)
						WHERE  CMM.CommunityRoleID IN(1,14) AND ISNULL(CGR.MemberActionID,2)=2)--Member
					GROUP BY  CommunityMemberID
					)Roles ON Roles.CommunityMemberID=CMM.CommunityMemberID
			
				INNER JOIN CommunityMemberActivation CMA WITH(NOLOCK)
							ON CMA.CommunityMemberID=CMM.CommunityMemberID	
				WHERE CCMT.CommunityClientID = @CommunityClientID	
					
					AND CMA.IsActive=1
						
				UNION All 
					SELECT Count(0) as CountMember,4 as InRole,'Deactivated Members' as Title
					FROM CommunityMemberMaster CMM WITH(NOLOCK)
					INNER JOIN CommunityClientMemberTxn CCMT WITH(NOLOCK)
						ON CCMT.CommunityMemberID=CMM.CommunityMemberID		
					
					
					INNER JOIN CommunityMemberActivation CMA WITH(NOLOCK)
							ON CMA.CommunityMemberID=CMM.CommunityMemberID
					WHERE CCMT.CommunityClientID = @CommunityClientID	
						AND CMA.IsActive=0
						
			END
	END TRY
	BEGIN CATCH
		EXEC uspErrorHandling;
	END CATCH;
	SET NOCOUNT OFF;
END

GO

