
CREATE PROCEDURE [Usp_SC_GetAll_CommunityGroup_With_MemberCount]
-- =============================================
-- Author:		Haresh Kyada
-- Create date: 15 FEB 2023
-- Description:	Get All Community Groups  By Admin
-- EXEC Usp_SC_GetAll_CommunityGroup_With_MemberCount 3620
-- =============================================
@CommunityClientID  INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		SELECT 
			CGM.CommunityGroupID
			,CGM.GroupName
			,MemberCount=(SELECT COUNT(CommunityMemberGroupID)  FROM CommunityMemberGroup MG WITH(NOLOCK)
				INNER JOIN CommunityMemberActivation CMA WITH(NOLOCK)
					ON CMA.CommunityMemberID=MG.CommunityMemberID
			WHERE MG.CommunityGroupID = CGM.CommunityGroupID AND CMA.ISActive=1) 
		FROM CommunityGroupMaster CGM WITH(NOLOCK)		
		INNER JOIN CommunityClient CC WITH(NOLOCK) ON CGM.CommunityClientID = CC.CommunityClientID
		WHERE CGM.CommunityClientID = @CommunityClientID 
		--AND CGM.IsActive = @IsIncludeInActive
	END TRY
	BEGIN CATCH	  
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

