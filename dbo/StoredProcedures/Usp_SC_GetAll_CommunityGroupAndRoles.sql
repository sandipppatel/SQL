
CREATE PROCEDURE [Usp_SC_GetAll_CommunityGroupAndRoles]
-- =============================================
-- Author:		Aravindhan
-- Create date: 19-Jan-2023
-- Description:	Get All Community Member groups and roles
-- EXEC Usp_SC_GetAll_CommunityGroupAndRoles 9540
-- Update to filter out the InActive Group and member in the group by Aravindhan on 12-May-2023
-- =============================================
@CommunityMemberID AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			CGM.CommunityGroupID
			,CGM.GroupName AS Name
			,CGM.GroupDescription AS Description
			,CGM.CommunityClientID
			,CC.CommunityClientName
			,CGC.GroupIcon
			,CGC.GroupTag
			,CGC.GroupImage
			,CGC.FileName
			,CGC.FileExtension
			,CGC.FileType
			,CMG.JoinedDate		
		    ,(select count(CommunityMemberGroupID)  from CommunityMemberGroup MG WITH(NOLOCK)
					 where MG.CommunityGroupID = CGM.CommunityGroupID And IsActive = 1) MemberCount
		   ,MenberRoles = (	  SELECT STUFF((SELECT  DISTINCT ','+ LTRIM(RTRIM(CRM.CommunityRoleText))
		   
			FROM CommunityGroupMemberRoleTxn cgmr
				LEFT JOIN CommunityMemberGroup cmg
					ON cmg.CommunityGroupID = cgmr.CommunityGroupID
					AND cmg.CommunityMemberID=cgmr.CommunityMemberID
				LEFT JOIN CommunityRoleMaster CRM
				on CRM.CommunityRoleID = cgmr.CommunityRoleID
				WHERE  cgmr.CommunityGroupID = CGM.CommunityGroupID AND CMG.CommunityMemberID = @CommunityMemberID  AND ISNULL(cgmr.MemberActionID,2)=2
				FOR XML PATH('')), 1, 1, '') )
			,MemberRoleIDs = (	  SELECT STUFF((SELECT DISTINCT ','+ LTRIM(RTRIM(CRM.CommunityRoleID))
			FROM CommunityGroupMemberRoleTxn cgmr
				LEFT JOIN CommunityMemberGroup cmg
					ON cmg.CommunityGroupID = cgmr.CommunityGroupID
					AND cmg.CommunityMemberID=cgmr.CommunityMemberID
				LEFT JOIN CommunityRoleMaster CRM
				on CRM.CommunityRoleID = cgmr.CommunityRoleID
				WHERE  cgmr.CommunityGroupID = CGM.CommunityGroupID AND CMG.CommunityMemberID = @CommunityMemberID AND  ISNULL(cgmr.MemberActionID,2)=2
				FOR XML PATH('')), 1, 1, '') )
				
			--	MenberRoles = (	  SELECT STUFF((SELECT ','+ LTRIM(RTRIM(CRM.CommunityRoleText))
			--FROM CommunityGroupMemberRoleTxn cgmr
			--	LEFT JOIN CommunityMemberGroup cmg
			--		ON cmg.CommunityGroupID = cgmr.CommunityGroupID
			--	LEFT JOIN CommunityRoleMaster CRM
			--	on CRM.CommunityRoleID = cgmr.CommunityRoleID
			--	WHERE  CMG.CommunityGroupID = CGM.CommunityGroupID
			--	FOR XML PATH('')), 1, 1, '') )
			,CMG.IsActive					
		FROM CommunityGroupMaster CGM WITH(NOLOCK)

		INNER JOIN CommunityMemberGroup CMG WITH(NOLOCK) ON CMG.CommunityGroupID = CGM.CommunityGroupID
		INNER JOIN CommunityClient CC WITH(NOLOCK) ON CGM.CommunityClientID = CC.CommunityClientID
		LEFT JOIN CommunityGroupConfiguration CGC WITH(NOLOCK) ON CGC.CommunityGroupID= CGM.CommunityGroupID	
		WHERE CMG.CommunityMemberID = @CommunityMemberID AND CMG.IsActive = 1 AND CGM.IsActive = 1


		
	END TRY
	BEGIN CATCH	  
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

