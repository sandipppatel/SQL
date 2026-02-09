CREATE PROCEDURE [usp_Delete_OfferLetterType]
-- =============================================
-- Author		: Sandip Patel
-- Create date	: 20-01-2016
-- Description	: Delete dbo.OfferLetterType
-- Parameters	: Exec [usp_Delete_OfferLetterType] 0
-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for OfferLetterType table
	@OfferLetterTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM OfferLetterType WITH(NOLOCK)
				WHERE OfferLetterTypeID = @OfferLetterTypeID
				)
		BEGIN
			DELETE
			FROM OfferLetterType
			WHERE OfferLetterTypeID = @OfferLetterTypeID

			SET @ID = @OfferLetterTypeID
		END
		
		SELECT @ID
     
	END TRY       
	BEGIN CATCH
		 EXEC dbo.uspErrorHandling 
		 SELECT 0
	END CATCH;
END

GO

