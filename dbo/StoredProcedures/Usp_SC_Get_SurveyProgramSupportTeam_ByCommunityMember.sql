
-- =============================================
-- Author:		Suchit Khunt
-- Create date: 12-10-2021
-- Description:	Get Survey Program Hiring Manager 
-- EXEC Usp_SC_Get_SurveyProgramSupportTeam_ByCommunityMember 5474
-- =============================================
CREATE PROCEDURE [Usp_SC_Get_SurveyProgramSupportTeam_ByCommunityMember]
@CommunityMemberId AS INT = 0
AS
BEGIN
SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @Email AS NVARCHAR(128) = ''; 
		SET @Email = (SELECT TOP 1 Email FROM CommunityMemberMaster WITH(NOLOCK) WHERE CommunityMemberID = @CommunityMemberId);
		SELECT TOP 1 * FROM SurveyProgramSupportTeam WHERE Email = @Email
	END TRY
	BEGIN CATCH 
	    EXEC uspErrorHandling;
	END CATCH;
SET NOCOUNT OFF;
END

GO

