

CREATE PROCEDURE [usp_Get_MSPMaster]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 1-06-2018
	-- Description	: MSPMaster for individual MSPMasterID
	--Parameters	: Exec [usp_Get_MSPMaster] @MSPMasterID = 1	
	-- =============================================
	@MSPMasterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;		

		SELECT MSPMasterID,
		MSPName 
		FROM MSPMaster WITH (NOLOCK)
		WHERE MSPMasterID = @MSPMasterID

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

