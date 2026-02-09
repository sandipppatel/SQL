



CREATE PROCEDURE [Beta_usp_Delete_IntensityType]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.IntensityType
	-- Parameters	: Exec [usp_Delete_IntensityType] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for IntensityType Table 
	@CompanyID tinyint=1
	,@IntensityTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM IntensityType WITH(NOLOCK)
				WHERE IntensityTypeID = @IntensityTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM IntensityType
			WHERE IntensityTypeID = @IntensityTypeID AND CompanyID=@CompanyID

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

