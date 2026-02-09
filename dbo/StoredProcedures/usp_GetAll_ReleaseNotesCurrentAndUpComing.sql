
CREATE PROCEDURE [usp_GetAll_ReleaseNotesCurrentAndUpComing]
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
		FROM ReleaseNotes WITH(NOLOCK)
		WHERE ReleaseType in(1,2) -- current and upcommnig 
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

