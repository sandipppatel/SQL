

CREATE PROCEDURE [Beta_usp_Get_BusinessTypeMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: BusinessTypeMaster for individual BusinessTypeID
	--Parameters	: Exec [Usp_Get_BusinessTypeMaster] @BusinessTypeID=1
	-- =============================================
	@CompanyID tinyint=1
	,@BusinessTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT BusinessTypeID
			,BusinessTypeText
		FROM BusinessTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 BusinessTypeID = @BusinessTypeID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

