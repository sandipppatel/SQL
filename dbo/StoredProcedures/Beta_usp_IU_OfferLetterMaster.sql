

CREATE PROCEDURE [Beta_usp_IU_OfferLetterMaster]
-- =============================================
-- Author :HARESH KYADA 
-- Create date	: 09/13/2017
-- Description	: Insert or update OfferLetterMaster for individual 
/*
	Parameters	: Exec [Usp_IU_OfferLetterMaster] 
*/
-- =============================================
	@OfferLetterID INT = 0
	,@OfferLetterName VARCHAR(100) = NULL
	,@OfferLetterNote VARCHAR(max) = NULL
	,@IsActive BIT = 0
	,@OfferLetterTypeID INT = 0
	,@CompanyID TINYINT=NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@OfferLetterName <> ''
				AND @OfferLetterName IS NOT NULL
				AND @OfferLetterNote <> ''
				AND @OfferLetterNote IS NOT NULL
				AND @CompanyID <> 0
				AND @CompanyID IS NOT NULL
				AND @OfferLetterTypeID <> 0
				AND @OfferLetterTypeID IS NOT NULL
				AND EXISTS (
						SELECT 1
						FROM CompanyMaster WITH (NOLOCK)
						WHERE CompanyID = @CompanyID
						)
				AND EXISTS (
						SELECT 1
						FROM OfferLetterType WITH (NOLOCK)
						WHERE OfferLetterTypeID = @OfferLetterTypeID
						)
				)
		BEGIN
			IF (
					NOT EXISTS (
						SELECT 1
						FROM OfferLetterMaster WITH (NOLOCK)
						WHERE OfferLetterID = @OfferLetterID
						)
					)
			BEGIN
				INSERT INTO [dbo].OfferLetterMaster (
					OfferLetterName
					,OfferLetterNote
					,CompanyID
					,IsActive
					,OfferLetterTypeID
					)
				VALUES (
					@OfferLetterName
					,@OfferLetterNote
					,@CompanyID
					,@IsActive
					,@OfferLetterTypeID
					)

				SET @ID = IDENT_CURRENT('OfferLetterMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].OfferLetterMaster
				SET OfferLetterName = @OfferLetterName
					,OfferLetterNote = @OfferLetterNote
					,CompanyID = @CompanyID
					,IsActive = @IsActive
					,OfferLetterTypeID = @OfferLetterTypeID
				WHERE OfferLetterID = @OfferLetterID

				SET @ID = @OfferLetterID
			END
		END

		SELECT @ID;
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
		SELECT 0;
	END CATCH;
END

GO

