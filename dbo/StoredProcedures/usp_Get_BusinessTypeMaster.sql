CREATE PROCEDURE [usp_Get_BusinessTypeMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 18-01-2016
	-- Description	: BusinessTypeMaster for individual BusinessTypeID
	--Parameters	: Exec [Usp_Get_BusinessTypeMaster] @BusinessTypeID=1
	-- =============================================
	@BusinessTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT BusinessTypeID
			,BusinessTypeText
		FROM BusinessTypeMaster WITH (NOLOCK)
		WHERE BusinessTypeID = @BusinessTypeID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

