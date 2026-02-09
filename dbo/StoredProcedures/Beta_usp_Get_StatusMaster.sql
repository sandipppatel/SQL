

CREATE PROCEDURE [Beta_usp_Get_StatusMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: StatusMaster for individual StatusID
	--Parameters	: Exec [Usp_Get_StatusMaster] @StatusID=1
	-- =============================================
	@StatusID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT StatusID
			,StatusName
			,StatusDescription
		FROM StatusMaster WITH (NOLOCK)
		WHERE StatusID = @StatusID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

