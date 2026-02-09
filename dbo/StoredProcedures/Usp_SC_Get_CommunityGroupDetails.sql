
CREATE PROCEDURE [Usp_SC_Get_CommunityGroupDetails]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 22-12-2022
-- Description:	Get community group details
-- EXEC Usp_SC_Get_CommunityGroupDetails 1188
-- =============================================
@CommunityGroupID AS INT = 0 
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
	 

		SELECT 
			TOP 1   CGM.CommunityGroupID
			,CGM.GroupName AS Name
			,CGM.GroupDescription  
			,CGM.CommunityClientID
			,CGM.Createddate

			,CC.CommunityClientName

			,CGC.GroupIcon
			,CGC.GroupTag
			,CGC.GroupImage
			,CGC.FileName
			,CGC.FileExtension
			,CGC.FileType
			,(SELECT COUNT(DISTINCT(CommunityMemberID)) FROM CommunityMemberGroup WHERE CommunityGroupID = @CommunityGroupID) AS MemberCount
			,EnableEvents=CASE WHEN Exists(SELECT 1 FROM CommunityEnableModuleTxn WITH(NOLOCK)
				 WHERE CommunityGroupID = CGM.CommunityGroupID AND CommunityModuleMasterID=1) THEN 1 ELSE 0 END
			,EnableMentorMentee=CASE WHEN Exists(SELECT 1 FROM CommunityEnableModuleTxn WITH(NOLOCK)
				 WHERE CommunityGroupID = CGM.CommunityGroupID AND CommunityModuleMasterID=6) THEN 1 ELSE 0 END
		FROM CommunityGroupMaster CGM WITH(NOLOCK)
		INNER JOIN CommunityMemberGroup CMG WITH(NOLOCK) ON CMG.CommunityGroupID = CGM.CommunityGroupID
		INNER JOIN CommunityClient CC WITH(NOLOCK) ON CGM.CommunityClientID = CC.CommunityClientID
		LEFT JOIN CommunityGroupConfiguration CGC WITH(NOLOCK) ON CGC.CommunityGroupID= CGM.CommunityGroupID
		WHERE CGM.CommunityGroupID = @CommunityGroupID
	END TRY
	BEGIN CATCH
	    IF @@TRANCOUNT > 0
	        ROLLBACK TRANSACTION;
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

