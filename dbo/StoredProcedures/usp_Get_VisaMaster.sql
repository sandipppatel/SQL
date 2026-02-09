CREATE PROCEDURE [usp_Get_VisaMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 22-01-2016
-- Description	: Get Single Record of dbo.VisaMaster
-- Parameters	: Exec [usp_Get_VisaMaster]  1
-- =============================================
 -- Parameters for VisaMaster table
 @VisaID int =0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;

  		SELECT 
  				VisaID, 
  				VisaName
  		FROM dbo.VisaMaster WITH(NOLOCK)
  		WHERE VisaID= @VisaID
     
	END TRY       
		  BEGIN CATCH
			 EXEC dbo.uspErrorHandling 
		END CATCH;
END

GO

