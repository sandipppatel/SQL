

CREATE PROCEDURE [Beta_usp_IU_OfferLetterType]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update OfferLetterType for individual 
/*
	Parameters	: Exec [Usp_IU_OfferLetterType] 
					@OfferLetterTypeID=1
					,@OfferLetterTypeText=N'Confirmation Letter'
*/
-- =============================================
	@OfferLetterTypeID INT = 0
	,@OfferLetterTypeText VARCHAR(100) = NULL
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@OfferLetterTypeText <> ''
				AND @OfferLetterTypeText IS NOT NULL
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM OfferLetterType WITH (NOLOCK)
						WHERE OfferLetterTypeID = @OfferLetterTypeID
						)
					)
				BEGIN
					INSERT INTO [dbo].OfferLetterType (OfferLetterTypeText,CompanyID )
					VALUES (@OfferLetterTypeText,@CompanyID )

					SET @ID = IDENT_CURRENT('OfferLetterType')
				END
			ELSE
				BEGIN
					UPDATE [dbo].OfferLetterType
						SET OfferLetterTypeText = @OfferLetterTypeText
						,CompanyID=@CompanyID
					WHERE OfferLetterTypeID = @OfferLetterTypeID

					SET @ID = @OfferLetterTypeID
				END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

