CREATE PROCEDURE [usp_Delete_DiscountTypeMaster]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 18-01-2016
-- Description	: Delete dbo.DiscountTypeMaster
-- Parameters	: Exec [usp_Delete_DiscountTypeMaster] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for DiscountTypeMaster Table 
	@DiscountTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM DiscountTypeMaster WITH(NOLOCK)
				WHERE DiscountTypeID = @DiscountTypeID
				)
		BEGIN
			DELETE
			FROM DiscountTypeMaster
			WHERE DiscountTypeID = @DiscountTypeID

			SET @ID = @DiscountTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

