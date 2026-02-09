

CREATE PROCEDURE [Beta_usp_Get_DepartmentMaster]
	-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: DepartmentMaster for individual DepartmentID
	--Parameters	: Exec [Usp_Get_DepartmentMaster] @DepartmentID=1
	-- =============================================
	@CompanyID TINYINT=NULL
	,@DepartmentID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT DepartmentID
			,DepartmentName
			,DepartmentDescription
		FROM DepartmentMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID AND  DepartmentID = @DepartmentID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

