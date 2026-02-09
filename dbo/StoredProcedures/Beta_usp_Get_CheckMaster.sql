

CREATE PROCEDURE [Beta_usp_Get_CheckMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: CheckMaster for individual CheckID
	--Parameters	: Exec [Usp_Get_CheckMaster] @CheckID=1
	-- =============================================
	@CompanyID tinyint=1
	,@CheckID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT CheckID
			,Checks
			,CreatedBy
			,CreatedDate
			,ModifiedBy
			,ModifiedDate
			,CompanyID
		FROM CheckMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 CheckID = @CheckID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

