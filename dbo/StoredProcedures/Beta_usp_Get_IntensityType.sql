


CREATE PROCEDURE [Beta_usp_Get_IntensityType]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 06-09-2017
	-- Description	: Get Single Record of dbo.IntensityType
	-- Parameters	: Exec [usp_Get_IntensityType] 1
						
-- =============================================
 -- Parameters for IntensityType Table
	@CompanyID tinyint=1
	,@IntensityTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				IntensityTypeID, 
  				IntensityTypeText
  		FROM dbo.IntensityType WITH(NOLOCK)
  		WHERE CompanyID=@CompanyID
			AND	 IntensityTypeID= @IntensityTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

