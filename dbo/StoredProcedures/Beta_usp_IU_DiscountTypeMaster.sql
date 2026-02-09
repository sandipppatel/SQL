

CREATE PROCEDURE [Beta_usp_IU_DiscountTypeMaster]
-- =============================================
-- Author		: HARESH KYADA
-- Create date	: 09/13/2017
-- Description	: Insert or update DiscountTypeMaster for individual 
/*
	Parameters	: Exec [Usp_IU_DiscountTypeMaster] 1,N'Standard'
*/
-- =============================================
	@DiscountTypeID INT = 0
	,@DiscountTypeText VARCHAR(50) = NULL
	,@CompanyID TINYINT =NULL
AS
BEGIN
	BEGIN TRY
		SET NOCOUNT ON;

		DECLARE @ID INT

		IF (
				@DiscountTypeText <> ''
				AND @DiscountTypeText IS NOT NULL
				)
		BEGIN
			IF (@DiscountTypeID=0 OR
					NOT EXISTS (
						SELECT 1
						FROM DiscountTypeMaster WITH (NOLOCK)
						WHERE DiscountTypeID = @DiscountTypeID
						)
					)
			BEGIN
				INSERT INTO [dbo].DiscountTypeMaster (DiscountTypeText,CompanyID)
				VALUES (RTRIM(LTRIM(@DiscountTypeText)),@CompanyID)

				SET @ID = IDENT_CURRENT('DiscountTypeMaster')
			END
			ELSE
			BEGIN
				UPDATE [dbo].DiscountTypeMaster
				SET DiscountTypeText = RTRIM(LTRIM(@DiscountTypeText))
					,CompanyID=@CompanyID
				WHERE DiscountTypeID = @DiscountTypeID


				SET @ID = @DiscountTypeID
			END
		END

		SELECT @ID
	END TRY

	BEGIN CATCH
		EXEC dbo.Usperrorhandling
	END CATCH;
END

GO

