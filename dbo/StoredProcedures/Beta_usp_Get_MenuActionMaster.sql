CREATE PROCEDURE [Beta_usp_Get_MenuActionMaster]
	-- =============================================
	-- Author: Haresh Kyada
	-- Create date	: 21-10-2020
	-- =============================================
	@MenuActionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT MenuActionID
			,MenuActionName			
		FROM MenuActionMaster WITH (NOLOCK)
		WHERE MenuActionID = @MenuActionID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

