

CREATE PROCEDURE [Beta_usp_Delete_CheckMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: delete for individual CheckID
	--Parameters	: Exec [usp_Delete_CheckMaster] @CheckID=1
	-- =============================================
	@CompanyID tinyint=1
	,@CheckID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
			DELETE	FROM CheckMaster 
			WHERE CheckID = @CheckID AND CompanyID=@CompanyID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

