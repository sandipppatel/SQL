

CREATE PROCEDURE [Beta_usp_Get_ActionMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: ActionMaster for individual ActionID
	--Parameters	: Exec [Usp_Get_ActionMaster] @ActionID=1
	-- =============================================
	@CompanyID tinyint=1
	,@ActionID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT ActionID
			,ActionName
			,ActionDescription
			,DisplayOrder
			,CompanyID
		FROM ActionMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 ActionID = @ActionID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

