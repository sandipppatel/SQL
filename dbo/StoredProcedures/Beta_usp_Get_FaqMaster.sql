


CREATE PROCEDURE [Beta_usp_Get_FaqMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 16-03-2020	
	-- =============================================
	@CompanyID tinyint=1
	,@FaqID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT FaqID
			,FaqQuestion
			,FaqAnswer			
		FROM FaqMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 FaqID = @FaqID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

