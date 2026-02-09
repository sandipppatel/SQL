
CREATE PROCEDURE [Beta_usp_GetAll_RequirementCloseStatusMaster]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 29-APR-2024
	-- Description	: Get All Record of dbo.RequirementCloseStatusMaster
	--Parameters	: Exec [Usp_GetAll_RequirementCloseStatusMaster] 
	-- =============================================	
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		SELECT RequirementCloseStatusID
				,CloseStatusName
				,CompanyID
				,COUNT(0) OVER () AS TotalCount
		FROM RequirementCloseStatusMaster WITH (NOLOCK)		
		ORDER BY RequirementCloseStatusID ASC 
		
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

