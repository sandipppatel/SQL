CREATE PROCEDURE [usp_Get_ActionMaster]
	-- =============================================
	-- Author		: Nikita Shah
	-- Create date	: 18-01-2016
	-- Description	: ActionMaster for individual ActionID
	--Parameters	: Exec [Usp_Get_ActionMaster] @ActionID=1	
	-- =============================================
	@ActionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT ActionID
			,ActionName
			,ActionDescription
			,DisplayOrder
		FROM ActionMaster WITH (NOLOCK)
		WHERE ActionID = @ActionID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

