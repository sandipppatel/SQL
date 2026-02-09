CREATE PROCEDURE [Usp_Get_PriorityMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 21-01-2016
	-- Description	: PriorityMaster for individual PriorityID
	--Parameters	: Exec [Usp_Get_PriorityMaster] @PriorityID=1
	-- =============================================
	@PriorityID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT PriorityID
			,PriorityText
		FROM PriorityMaster WITH (NOLOCK)
		WHERE PriorityID = @PriorityID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

