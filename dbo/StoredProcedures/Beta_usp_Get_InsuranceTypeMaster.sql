

CREATE PROCEDURE [Beta_usp_Get_InsuranceTypeMaster]
	-- =============================================
	-- Author		: Sweta Rana
	-- Create date	: 16-8-2019
	-- Description	: InsuranceTypeMaster for individual 
	--Parameters	: Exec [Beta_usp_Get_InsuranceTypeMaster] @@InsuranceTypeID=1
	-- =============================================
	@CompanyID tinyint=1
	,@InsuranceTypeID INT = 0
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;
		SELECT InsuranceTypeID,
		InsuranceName
		FROM InsuranceTypeMaster WITH (NOLOCK)
		WHERE CompanyID=@CompanyID
			AND	 InsuranceTypeID = @InsuranceTypeID
		OPTION (RECOMPILE);
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

