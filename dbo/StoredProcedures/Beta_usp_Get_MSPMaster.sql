
CREATE PROCEDURE [Beta_usp_Get_MSPMaster]
	-- =============================================
	-- Author		: Shailesh Desai
	-- Create date	: 20-Aug-2020
	-- Description	: MSPMaster for individual MSPMasterID
	--Parameters	: Exec [Beta_usp_Get_MSPMaster] @MSPMasterID = 1	
	-- =============================================
	@CompanyID tinyint=1,
	@MSPMasterID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;		

		SELECT MSPMasterID,
		MSPName 
		FROM MSPMaster WITH (NOLOCK)
		WHERE MSPMasterID = @MSPMasterID
		AND CompanyID=@CompanyID

		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

