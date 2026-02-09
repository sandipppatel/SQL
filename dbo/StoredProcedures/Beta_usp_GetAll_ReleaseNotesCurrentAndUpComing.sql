
CREATE PROCEDURE [Beta_usp_GetAll_ReleaseNotesCurrentAndUpComing]
-- =============================================
-- Author		: Haresh Kyada
-- Create date	: 08/26/2016
-- Description	: Get All Record of current and UpComming ReleaseNotes 
--Parameters	: Exec [usp_GetAll_ReleaseNotesCurrentAndUpComing] 
-- =============================================
	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT ReleaseID
			,[Description] 
			,ReleaseDates
			,ReleaseType
			,VersionNumber
			,UM.UserID		
			,UM.DisplayUserName	
		FROM ReleaseNotes RN WITH(NOLOCK)
			LEFT  join UserMAster UM WITH(NOLOCK)
				ON UM.UserID=RN.UserID
		WHERE ReleaseType in(1,2) -- current and upcommnig 
	ORDER BY ReleaseDates DESC, ReleaseType ASC 
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

