


CREATE PROCEDURE [Beta_usp_Delete_OfferLetterType]
-- =============================================
	-- Author		: Haresh Kyada
	-- Create date	: 24-09-2017
	-- Description	: Delete dbo.OfferLetterType
	-- Parameters	: Exec [usp_Delete_OfferLetterType] 0
	-- return value :null(doesnot exist) and 0(FK REFERENCE constraint)						
-- =============================================
 -- Parameters for OfferLetterType table
	@CompanyID tinyint=1
	,@OfferLetterTypeID INT = 0 
AS
BEGIN
	BEGIN TRY
	SET NOCOUNT ON;
		
		DECLARE @ID INT

		IF EXISTS (
				SELECT 1
				FROM OfferLetterType WITH(NOLOCK)
				WHERE OfferLetterTypeID = @OfferLetterTypeID AND CompanyID=@CompanyID
				)
		BEGIN
			DELETE
			FROM OfferLetterType
			WHERE OfferLetterTypeID = @OfferLetterTypeID AND CompanyID=@CompanyID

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

