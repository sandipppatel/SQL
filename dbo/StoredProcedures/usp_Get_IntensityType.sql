CREATE PROCEDURE [usp_Get_IntensityType]
-- =============================================
-- Author		: Nikita shah
-- Create date	: 20-01-2016
-- Description	: Get Single Record of dbo.IntensityType
-- Parameters	: Exec [usp_Get_IntensityType] 1
						
-- =============================================
 -- Parameters for IntensityType Table
 @IntensityTypeID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				IntensityTypeID, 
  				IntensityTypeText
  		FROM dbo.IntensityType WITH(NOLOCK)
  		WHERE IntensityTypeID= @IntensityTypeID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

