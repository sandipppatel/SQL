CREATE PROCEDURE [usp_Delete_IntensityType]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Delete dbo.IntensityType
-- Parameters	: Exec [usp_Delete_IntensityType] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for IntensityType Table 
	@IntensityTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM IntensityType WITH(NOLOCK)
				WHERE IntensityTypeID = @IntensityTypeID
				)
		BEGIN
			DELETE
			FROM IntensityType
			WHERE IntensityTypeID = @IntensityTypeID

			SET @ID = @IntensityTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

