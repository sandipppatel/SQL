

CREATE PROCEDURE [usp_Get_CheckMaster]
	-- =============================================
	-- Author		: Nehal T
	-- Create date	: 08/24/2017
	-- Description	: CheckMaster for individual CheckID
	--Parameters	: Exec [Usp_Get_CheckMaster] @CheckID=1
	-- =============================================
	@CheckID INT = 0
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
		FROM CheckMaster WITH (NOLOCK)
		WHERE CheckID = @CheckID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

