CREATE PROCEDURE [Beta_usp_Get_IndustryTypeMaster]
-- =============================================
	-- Author		: Drashti patel
	-- Create date	: 20-11-2024
	-- Description	: Get Single Record of dbo.IndustryTypeMaster
	-- Parameters	: Exec [usp_Get_IndustryTypeMaster] 1
						
-- =============================================
 -- Parameters for IntensityType Table
	@CompanyID tinyint=1
	,@IndustryTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				IndustryTypeID, 
  				IndustryTypeName,
				IsActive
  		FROM dbo.IndustryTypeMaster WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 IndustryTypeID= @IndustryTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

