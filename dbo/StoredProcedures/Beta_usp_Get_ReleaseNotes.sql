

CREATE PROCEDURE [Beta_usp_Get_ReleaseNotes]
	-- =============================================
	-- Author		: Nehal T
	-- Create date	: 06/23/2016
	-- Description	: ReleaseNotes for individual ReleaseID
	--Parameters	: Exec [Usp_Get_ReleaseNotes] @ReleaseID=1
	-- =============================================
	@ReleaseID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT ReleaseID
			,[Description]
			,ReleaseDates
			,ReleaseType
			,VersionNumber
			,UserID
		FROM ReleaseNotes WITH (NOLOCK)
		WHERE ReleaseID = @ReleaseID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

