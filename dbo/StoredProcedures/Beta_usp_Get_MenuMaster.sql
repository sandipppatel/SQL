

CREATE PROCEDURE [Beta_usp_Get_MenuMaster]
	@MenuID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT MenuID
				,ParentID
				,MenuTitle
				,[Description]
				,ResourceKey
		FROM MenuMaster WITH (NOLOCK)
		WHERE MenuID = @MenuID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

