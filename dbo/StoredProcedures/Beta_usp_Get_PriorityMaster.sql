

CREATE PROCEDURE [Beta_usp_Get_PriorityMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: PriorityMaster for individual PriorityID
	--Parameters	: Exec [Usp_Get_PriorityMaster] @PriorityID=1
	-- =============================================
	@CompanyID tinyint=1
	,@PriorityID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT PriorityID
			,PriorityText
		FROM PriorityMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 PriorityID = @PriorityID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

