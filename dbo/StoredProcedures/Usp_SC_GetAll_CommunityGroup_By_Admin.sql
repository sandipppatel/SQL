
CREATE PROCEDURE [Usp_SC_GetAll_CommunityGroup_By_Admin]
-- =============================================
-- Author:		Sunil Patel
-- Create date: 17th Jan 2023
-- Description:	Get All Community Groups Created By Admin
-- EXEC Usp_SC_GetAll_CommunityGroup_By_Admin 3620
-- =============================================
@CommunityClientID AS INT = 0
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
		INNER JOIN CommunityClient CC WITH(NOLOCK) ON CGM.CommunityClientID = CC.CommunityClientID
		LEFT JOIN CommunityGroupConfiguration CGC WITH(NOLOCK) ON CGC.CommunityGroupID= CGM.CommunityGroupID
		WHERE CGM.CommunityClientID = @CommunityClientID and CGM.IsActive = 1
	END TRY
	BEGIN CATCH	  
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

