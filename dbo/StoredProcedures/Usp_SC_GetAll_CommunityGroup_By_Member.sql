
CREATE PROCEDURE [Usp_SC_GetAll_CommunityGroup_By_Member]
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 20-12-2022
-- Description:	Get All Community Members by Client
-- EXEC Usp_SC_GetAll_CommunityGroup_By_Member 3758, 9565

-- Revised History:
--  Name : Sunil Patel
--	Date : 17/01/2023
--	DESC : 1)Remove unused rollback transaction 2)Resolve issue of community group not showing in my group after joining.
-- =============================================
@CommunityClientID AS INT = 0,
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
		FROM CommunityGroupMaster CGM WITH(NOLOCK)
		INNER JOIN CommunityMemberGroup CMG WITH(NOLOCK) ON CMG.CommunityGroupID = CGM.CommunityGroupID
		INNER JOIN CommunityClient CC WITH(NOLOCK) ON CGM.CommunityClientID = CC.CommunityClientID
		LEFT JOIN CommunityGroupConfiguration CGC WITH(NOLOCK) ON CGC.CommunityGroupID= CGM.CommunityGroupID
		WHERE CMG.CommunityMemberID = @CommunityMemberID AND (CGM.CommunityClientID = @CommunityClientID OR (@CommunityClientID = 0 AND 1=1)) 
		and CMG.IsActive = 1 and CGM.IsActive = 1
	END TRY
	BEGIN CATCH	  
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

