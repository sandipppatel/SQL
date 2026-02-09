CREATE PROCEDURE [usp_Get_DepartmentMaster]
	-- =============================================
	-- Author: Nikita Shah
	-- Create date	: 20-01-2016
	-- Description	: DepartmentMaster for individual DepartmentID
	--Parameters	: Exec [Usp_Get_DepartmentMaster] @DepartmentID=1
	-- =============================================
	@DepartmentID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT DepartmentID
			,DepartmentName
			,DepartmentDescription
		FROM DepartmentMaster WITH (NOLOCK)
		WHERE DepartmentID = @DepartmentID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

